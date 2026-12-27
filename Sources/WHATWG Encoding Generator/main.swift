guard CommandLine.arguments.count == 2, let name = CommandLine.arguments.last else { throw Generator.Error.usage }
print(try Generator(reading: name).source, terminator: "")
