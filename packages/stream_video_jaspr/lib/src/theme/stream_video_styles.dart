import 'package:jaspr/dom.dart';

/// The stylesheet backing every component in this package.
///
/// [StreamVideoProvider] renders it unless `injectStyles` is false. Colours
/// resolve through the custom properties of [StreamVideoTheme.cssVariables],
/// and every class is prefixed `sv-`, so it sits next to `stream_chat_jaspr`'s
/// `sc-` sheet without collisions.
final List<StyleRule> streamVideoStyles = [
  css('.sv-root', [
    css('&').styles(raw: {
      'font-family': 'var(--sv-font-family)',
      'color': 'var(--sv-text-primary)',
      'background': 'var(--sv-background)',
      'box-sizing': 'border-box',
      'height': '100%',
      '-webkit-font-smoothing': 'antialiased',
    }),
    css('*').styles(raw: {'box-sizing': 'border-box'}),
  ]),
  css('.sv-icon').styles(raw: {
    'width': '1em',
    'height': '1em',
    'flex': '0 0 auto',
    'display': 'block',
  }),

  // ------------------------------------------------------------ video --
  css('.sv-renderer').styles(raw: {
    'position': 'absolute',
    'inset': '0',
    'display': 'flex',
  }),
  css('.sv-video').styles(raw: {
    'width': '100%',
    'height': '100%',
    'object-fit': 'cover',
    'background': '#000',
    'display': 'block',
  }),
  css('.sv-video--contain').styles(raw: {'object-fit': 'contain'}),
  css('.sv-video--mirror').styles(raw: {'transform': 'scaleX(-1)'}),

  // ------------------------------------------------------------- tile --
  css('.sv-tile').styles(raw: {
    'position': 'relative',
    'overflow': 'hidden',
    'border-radius': 'var(--sv-radius)',
    'background': 'var(--sv-surface)',
    'min-width': '0',
    'min-height': '0',
    'color': '#fff',
  }),
  // Inset, so the ring never changes the tile's size.
  css('.sv-tile::after').styles(raw: {
    'content': "''",
    'position': 'absolute',
    'inset': '0',
    'border-radius': 'inherit',
    'pointer-events': 'none',
    'transition': 'box-shadow 120ms ease',
  }),
  css('.sv-tile--speaking::after').styles(raw: {
    'box-shadow': 'inset 0 0 0 3px var(--sv-speaking)',
  }),
  css('.sv-tile__placeholder').styles(raw: {
    'width': '100%',
    'height': '100%',
    'display': 'flex',
    'align-items': 'center',
    'justify-content': 'center',
  }),
  css('.sv-tile__label').styles(raw: {
    'position': 'absolute',
    'left': '8px',
    'bottom': '8px',
    'max-width': 'calc(100% - 16px)',
    'display': 'flex',
    'align-items': 'center',
    'gap': '6px',
    'padding': '4px 8px',
    'border-radius': '6px',
    'background': 'rgba(0, 0, 0, 0.6)',
    'font-size': '13px',
  }),
  css('.sv-tile__name').styles(raw: {
    'overflow': 'hidden',
    'text-overflow': 'ellipsis',
    'white-space': 'nowrap',
  }),
  css('.sv-tile__muted').styles(raw: {'color': 'var(--sv-danger)'}),

  css('.sv-avatar').styles(raw: {
    'position': 'relative',
    'width': 'clamp(48px, 30%, 120px)',
    'aspect-ratio': '1',
    'border-radius': '50%',
    'display': 'flex',
    'align-items': 'center',
    'justify-content': 'center',
    'overflow': 'hidden',
    'color': '#fff',
    'font-weight': '600',
    'font-size': 'clamp(16px, 3vw, 40px)',
  }),
  css('.sv-avatar__image').styles(raw: {
    'position': 'absolute',
    'inset': '0',
    'width': '100%',
    'height': '100%',
    'object-fit': 'cover',
  }),

  // ----------------------------------------------------------- layout --
  css('.sv-grid').styles(raw: {
    'display': 'grid',
    'grid-template-columns': 'repeat(var(--sv-grid-columns), minmax(0, 1fr))',
    'grid-template-rows': 'repeat(var(--sv-grid-rows), minmax(0, 1fr))',
    'gap': '8px',
    'height': '100%',
  }),
  css('.sv-spotlight').styles(raw: {
    'display': 'flex',
    'gap': '8px',
    'height': '100%',
  }),
  css('.sv-spotlight__stage').styles(raw: {
    'flex': '1 1 auto',
    'display': 'flex',
    'min-width': '0',
  }),
  css('.sv-spotlight__stage > .sv-tile').styles(raw: {'flex': '1'}),
  css('.sv-spotlight__strip').styles(raw: {
    'flex': '0 0 220px',
    'display': 'flex',
    'flex-direction': 'column',
    'gap': '8px',
    'overflow-y': 'auto',
  }),
  css('.sv-spotlight__strip > .sv-tile').styles(raw: {
    'flex': '0 0 auto',
    'aspect-ratio': '16 / 10',
  }),
  css.media(MediaQuery.screen(maxWidth: 720.px), [
    css('.sv-spotlight').styles(raw: {'flex-direction': 'column'}),
    css('.sv-spotlight__strip').styles(raw: {
      'flex': '0 0 120px',
      'flex-direction': 'row',
      'overflow-x': 'auto',
      'overflow-y': 'hidden',
    }),
    css('.sv-spotlight__strip > .sv-tile').styles(raw: {'height': '100%'}),
  ]),

  // ------------------------------------------------------------- call --
  css('.sv-call').styles(raw: {
    'display': 'flex',
    'flex-direction': 'column',
    'height': '100%',
    'background': 'var(--sv-background)',
  }),
  css('.sv-call__header').styles(raw: {
    'display': 'flex',
    'align-items': 'center',
    'justify-content': 'space-between',
    'gap': '12px',
    'padding': '12px 16px',
  }),
  css('.sv-call__heading').styles(raw: {
    'display': 'flex',
    'align-items': 'baseline',
    'gap': '12px',
    'min-width': '0',
  }),
  css('.sv-call__title').styles(raw: {
    'font-weight': '600',
    'overflow': 'hidden',
    'text-overflow': 'ellipsis',
    'white-space': 'nowrap',
  }),
  css('.sv-call__duration').styles(raw: {
    'color': 'var(--sv-text-secondary)',
    'font-variant-numeric': 'tabular-nums',
    'font-size': '14px',
  }),
  css('.sv-call__meta').styles(raw: {'display': 'flex', 'gap': '8px'}),
  css('.sv-pill').styles(raw: {
    'display': 'inline-flex',
    'align-items': 'center',
    'gap': '6px',
    'padding': '4px 10px',
    'border-radius': '999px',
    'background': 'var(--sv-surface-raised)',
    'font-size': '13px',
  }),
  css('.sv-pill--rec').styles(raw: {
    'background': 'var(--sv-danger)',
    'color': 'var(--sv-on-danger)',
  }),
  css('.sv-call__body').styles(raw: {
    'flex': '1 1 auto',
    'display': 'flex',
    'gap': '8px',
    'min-height': '0',
    'padding': '0 16px',
  }),
  css('.sv-call__stage').styles(raw: {
    'flex': '1 1 auto',
    'min-width': '0',
  }),
  css('.sv-call__side').styles(raw: {
    'flex': '0 0 360px',
    'display': 'flex',
    'flex-direction': 'column',
    'min-height': '0',
    'border-radius': 'var(--sv-radius)',
    'overflow': 'hidden',
    'background': 'var(--sv-surface-raised)',
  }),
  css.media(MediaQuery.screen(maxWidth: 900.px), [
    // The panel covers the stage rather than squeezing it.
    css('.sv-call__body').styles(raw: {'position': 'relative'}),
    css('.sv-call__side').styles(raw: {
      'position': 'absolute',
      'inset': '0 16px',
      'z-index': '2',
    }),
  ]),
  css('.sv-banner').styles(raw: {
    'display': 'flex',
    'align-items': 'center',
    'justify-content': 'center',
    'gap': '8px',
    'margin': '0 16px 8px',
    'padding': '8px 12px',
    'border-radius': '8px',
    'border': 'none',
    'font': 'inherit',
    'font-size': '14px',
    'background': 'var(--sv-surface-raised)',
    'color': 'var(--sv-text-primary)',
  }),
  css('.sv-banner--action').styles(raw: {
    'cursor': 'pointer',
    'background': 'var(--sv-primary)',
    'color': 'var(--sv-on-primary)',
  }),

  // --------------------------------------------------------- controls --
  css('.sv-controls').styles(raw: {
    'display': 'flex',
    'justify-content': 'center',
    'gap': '12px',
    'padding': '16px',
  }),
  css('.sv-controls--inline').styles(raw: {'padding': '0'}),
  css('.sv-control').styles(raw: {
    'position': 'relative',
    'width': '48px',
    'height': '48px',
    'border-radius': '50%',
    'border': 'none',
    'display': 'flex',
    'align-items': 'center',
    'justify-content': 'center',
    'font-size': '22px',
    'cursor': 'pointer',
    'background': 'var(--sv-surface-raised)',
    'color': 'var(--sv-text-primary)',
    'transition': 'filter 120ms ease',
  }),
  css('.sv-control:hover').styles(raw: {'filter': 'brightness(1.15)'}),
  css('.sv-control:focus-visible').styles(raw: {
    'outline': '2px solid var(--sv-primary)',
    'outline-offset': '2px',
  }),
  css('.sv-control--active').styles(raw: {
    'background': 'var(--sv-primary)',
    'color': 'var(--sv-on-primary)',
  }),
  css('.sv-control--danger').styles(raw: {
    'background': 'var(--sv-danger)',
    'color': 'var(--sv-on-danger)',
  }),
  css('.sv-control__badge').styles(raw: {
    'position': 'absolute',
    'top': '-4px',
    'right': '-4px',
    'min-width': '18px',
    'height': '18px',
    'padding': '0 5px',
    'border-radius': '9px',
    'background': 'var(--sv-danger)',
    'color': 'var(--sv-on-danger)',
    'font-size': '11px',
    'font-weight': '600',
    'line-height': '18px',
  }),

  // ------------------------------------------------------------ lobby --
  css('.sv-lobby').styles(raw: {
    'height': '100%',
    'display': 'flex',
    'align-items': 'center',
    'justify-content': 'center',
    'padding': '16px',
    'overflow-y': 'auto',
  }),
  css('.sv-lobby__card').styles(raw: {
    'width': 'min(560px, 100%)',
    'display': 'flex',
    'flex-direction': 'column',
    'align-items': 'center',
    'gap': '16px',
  }),
  css('.sv-lobby__title').styles(raw: {'margin': '0', 'font-size': '24px'}),
  css('.sv-lobby__subtitle').styles(raw: {
    'margin': '0',
    'color': 'var(--sv-text-secondary)',
  }),
  css('.sv-lobby__preview').styles(raw: {
    'width': '100%',
    'aspect-ratio': '16 / 10',
  }),
  css('.sv-lobby__error').styles(raw: {
    'margin': '0',
    'color': 'var(--sv-danger)',
    'font-size': '14px',
  }),
  css('.sv-lobby__actions').styles(raw: {'display': 'flex', 'gap': '12px'}),
  css('.sv-button').styles(raw: {
    'border': 'none',
    'border-radius': '999px',
    'padding': '12px 24px',
    'font': 'inherit',
    'font-weight': '600',
    'cursor': 'pointer',
    'background': 'var(--sv-primary)',
    'color': 'var(--sv-on-primary)',
  }),
  css('.sv-button:disabled').styles(raw: {'opacity': '0.5', 'cursor': 'default'}),
  css('.sv-button--secondary').styles(raw: {
    'background': 'var(--sv-surface-raised)',
    'color': 'var(--sv-text-primary)',
    'border': '1px solid var(--sv-border)',
  }),
];
