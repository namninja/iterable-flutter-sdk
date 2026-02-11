# Contributing to Iterable Flutter SDK

Thank you for your interest in contributing to the Iterable Flutter SDK!

## Code of Conduct

Please note that this project is released with a Contributor Code of Conduct. By participating in this project you agree to abide by its terms.

## How to Contribute

### Reporting Bugs

Before creating bug reports, please check the existing issues list as you might find that the issue has already been reported. When creating a bug report, please include as many details as possible:

- Use a clear and descriptive title
- Describe the exact steps to reproduce the problem
- Provide specific examples to demonstrate the steps
- Describe the behavior you observed and what behavior you expected
- Include Flutter version, iOS/Android version, and SDK version
- Include code snippets and stack traces when relevant

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

- Use a clear and descriptive title
- Provide a detailed description of the suggested enhancement
- Provide specific examples to demonstrate the feature
- Explain why this enhancement would be useful

### Pull Requests

1. Fork the repository
2. Create a new branch from `main` for your feature or bugfix
3. Make your changes
4. Add or update tests as needed
5. Ensure the test suite passes
6. Update documentation as needed
7. Commit your changes using clear commit messages
8. Push to your fork
9. Submit a pull request to the `main` branch

#### Pull Request Guidelines

- Follow the existing code style
- Write clear, descriptive commit messages
- Include tests for new features
- Update documentation for API changes
- Keep pull requests focused on a single feature or fix
- Reference any related issues in your PR description

### Development Setup

1. Clone the repository:
```bash
git clone https://github.com/Iterable/iterable-flutter-sdk.git
cd iterable-flutter-sdk
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the example app:
```bash
cd example
flutter pub get
flutter run
```

### Code Style

- Follow the [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use `flutter analyze` to check for linting issues
- Format code with `flutter format .`
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused

### Testing

- Write unit tests for new functionality
- Ensure all tests pass before submitting a PR
- Run tests with `flutter test`
- Test on both iOS and Android platforms

### Documentation

- Update README.md for user-facing changes
- Update CHANGELOG.md following the existing format
- Add inline documentation for public APIs
- Update example app if adding new features

## Release Process

The Iterable team handles releases. If you're a maintainer:

1. Update version in `pubspec.yaml`
2. Update `CHANGELOG.md` with release notes
3. Create a new release tag
4. Publish to pub.dev

## Questions?

Feel free to create an issue for questions or reach out to your Iterable customer success manager.

## License

By contributing to the Iterable Flutter SDK, you agree that your contributions will be licensed under its MIT License.
