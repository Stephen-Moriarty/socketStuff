import haxe.Json;
import sys.net.Host;
import sys.net.Socket;

class Client {
    public var client:Socket;
    public var edit:Message = {
        playerData: {
            position: {
                x: 0,
                y: 0
            }
        },
        character: "a",
        dude: 0
    };

    public function new() {
        var args = Sys.args();
        if (args.length == 0) {
            trace('Usage: Client <server ip / hostname>');
            Sys.exit(1);
            return;
        }

        var server = args[0];
        trace("Connecting to "+ server+":"+8112);
        client = new Socket();

        try {
            client.connect(new Host(server), 8112);
        } catch (e:Dynamic) {
            trace('Failed to connect. Goodbye.');
            Sys.exit(2);
        }
        Sys.println("Connected successfully.");
        client.setBlocking(true);
        while (true) {
            var char = Sys.stdin().readLine().charAt(0);
            edit.character = Std.string(char);
            client.write(Json.stringify(edit) + "\r\n");
            client.output.flush();
            edit = Json.parse(client.input.readLine());
        }
        client.close();
        trace('Closed socket. Goodbye!');
    }
    public static function main(){
        new Client();
    }
}
