guard CommandLine.arguments.count == 2 else { throw Generator.Error.usage }
print(try Generator(reading: CommandLine.arguments[1]).source, terminator: "")
