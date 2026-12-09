import { currentLanguage, t } from '../lib/locale';
import { PhaseGuidanceHeader } from './PhaseGuidanceHeader';
import { PhaseGuidanceOrnamentDivider } from './PhaseGuidanceOrnamentDivider';

type Props = {
  modeLabel: string;
  guidanceText: string;
  variant: 'desktop' | 'mobile';
  showObserveNote: boolean;
};

/** Ornament divider → OBSERVE + sector cue (below the dial). */
export function DialPostRingGuidance({ modeLabel, guidanceText, variant, showObserveNote }: Props) {
  return (
    <div className={`dial-post-ring-guidance dial-post-ring-guidance--${variant}`}>
      <PhaseGuidanceOrnamentDivider className="phase-guidance-divider--post-ring" />
      <PhaseGuidanceHeader
        modeLabel={modeLabel}
        guidanceText={guidanceText}
        className={variant === 'desktop' ? 'phase-guidance-header--desktop' : 'phase-guidance-header--mobile'}
      />
      {showObserveNote ? (
        <p className="phase-guidance-note" dir="auto" lang={currentLanguage()}>
          {t('observeNote')}
        </p>
      ) : null}
    </div>
  );
}
