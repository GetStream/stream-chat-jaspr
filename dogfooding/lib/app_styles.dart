import 'package:jaspr/dom.dart';

/// Styles for the app's own pages. The call itself is styled by
/// `streamVideoStyles`, and the chat panel by `streamChatStyles`.
final List<StyleRule> appStyles = [
  css('.df-page').styles(raw: {
    'height': '100%',
    'display': 'flex',
    'align-items': 'center',
    'justify-content': 'center',
    'padding': '16px',
    'overflow-y': 'auto',
  }),
  css('.df-card').styles(raw: {
    'width': 'min(440px, 100%)',
    'display': 'flex',
    'flex-direction': 'column',
    'gap': '14px',
    'padding': '28px',
    'border-radius': '16px',
    'background': 'var(--sv-surface)',
    'border': '1px solid var(--sv-border)',
  }),
  css('.df-title').styles(raw: {
    'margin': '0',
    'font-size': '22px',
    'font-weight': '700',
  }),
  css('.df-subtitle').styles(raw: {
    'margin': '0',
    'color': 'var(--sv-text-secondary)',
    'font-size': '14px',
    'line-height': '1.5',
  }),
  css('.df-field').styles(raw: {
    'display': 'flex',
    'flex-direction': 'column',
    'gap': '6px',
    'font-size': '13px',
    'color': 'var(--sv-text-secondary)',
  }),
  css('.df-input').styles(raw: {
    'width': '100%',
    'padding': '10px 12px',
    'border-radius': '8px',
    'border': '1px solid var(--sv-border)',
    'background': 'var(--sv-surface-raised)',
    'color': 'var(--sv-text-primary)',
    'font': 'inherit',
    'font-size': '15px',
  }),
  css('.df-input:focus').styles(raw: {
    'outline': '2px solid var(--sv-primary)',
    'outline-offset': '-1px',
  }),
  css('.df-wide').styles(raw: {'width': '100%'}),
  css('.df-error').styles(raw: {
    'margin': '0',
    'color': 'var(--sv-danger)',
    'font-size': '14px',
  }),
  css('.df-muted').styles(raw: {'color': 'var(--sv-text-secondary)'}),
  css('.df-link').styles(raw: {
    'border': 'none',
    'background': 'none',
    'padding': '4px',
    'color': 'var(--sv-primary)',
    'font': 'inherit',
    'cursor': 'pointer',
  }),
  css('.df-userbar').styles(raw: {
    'display': 'flex',
    'align-items': 'center',
    'gap': '8px',
    'font-size': '14px',
  }),
  css('.df-userbar > .df-link').styles(raw: {'margin-left': 'auto'}),
  css('.df-divider').styles(raw: {
    'text-align': 'center',
    'color': 'var(--sv-text-secondary)',
    'font-size': '13px',
  }),
  css('.df-join').styles(raw: {'display': 'flex', 'gap': '8px'}),
  // The chat panel fills the call's side column.
  css('.sv-call__side > .sc-root').styles(raw: {
    'flex': '1',
    'min-height': '0',
    'display': 'flex',
    'flex-direction': 'column',
  }),
  css('.sv-call__side .sc-conversation').styles(raw: {
    'flex': '1',
    'min-height': '0',
  }),
];
