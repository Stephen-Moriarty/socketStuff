import haxe.Json;
import sys.net.Socket;
import sys.net.Host;

class Server {
	static function main() {
		var server = new Socket();
		server.bind(new Host(Sys.args()[0]), 8112);
		server.listen(10);

		var clients:Array<Socket> = [];

		trace("Server running on port "+server.host().port);

		while (true) {
			// Build read list: server socket + all clients
			var readList = [server];
			for (c in clients){
                readList.push(c);
            }
				

			// Wait for activity (blocks until something happens)
			var ready = Socket.select(readList, [], [], null);

			// Check each ready socket
			for (sock in ready.read) {
				if (sock == server) {
					// New client connection
					var client = server.accept();
					clients.push(client);
					trace("Client connected");
				} else {
					// Existing client sent data
					var data:Message = Json.parse(sock.input.readLine());
					try {
						switch (data.character) {
							case "d":
								data.playerData.position.x++;
							case "s":
								data.playerData.position.y++;
							case "a":
								data.playerData.position.x--;
							case "w":
								data.playerData.position.y--;
						}
						trace(data);
						// send data back:
						sock.output.writeString(Json.stringify(data) + "\r\n");
						sock.output.flush();
					} catch (e:Dynamic) {
						trace("Client disconnected");
						clients.remove(sock);
						sock.close();
					}
				}
			}
		}
	}


}
