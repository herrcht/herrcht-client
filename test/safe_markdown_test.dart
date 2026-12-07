import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/utils/safe_markdown.dart';

void main() {
  test('restores leading &gt; to blockquote > while keeping HTML tags escaped', () {
    const serverPayload =
        '# Regras\n&gt; Citação oficial\n  &gt; Subcitação\nTexto normal 5 &gt; 3 e &lt;script&gt;alert(1)&lt;/script&gt;';

    final rendered = SafeMarkdown.prepareForRendering(serverPayload);

    expect(
      rendered,
      '# Regras\n> Citação oficial\n  > Subcitação\nTexto normal 5 &gt; 3 e &lt;script&gt;alert(1)&lt;/script&gt;',
    );
  });
}