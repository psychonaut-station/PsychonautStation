import {
  Box,
  Icon,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

export type CompetencyEntry = {
  id: string;
  name: string;
  desc: string;
  tier: number;
  tier_name: string;
  color: string;
  owned: BooleanLike;
  prerequisites: string[];
  /** Learning-by-doing points earned so far. */
  practice: number;
  /** Points needed to learn it by doing; 0 when it cannot be learned that way. */
  practice_needed: number;
};

/** Payload of build_competency_ui_data(). */
export type CompetencyData = {
  disabled: BooleanLike;
  is_teacher: BooleanLike;
  is_omnicompetent: BooleanLike;
  competencies: CompetencyEntry[];
};

const COMPETENCY_TIERS = [
  { tier: 1, title: 'Basic' },
  { tier: 2, title: 'Intermediate' },
  { tier: 3, title: 'Advanced' },
] as const;

/** Lists every competency by tier, with what has been learned and practiced so far. */
export const CompetencyOverview = (props: { data: CompetencyData }) => {
  const { disabled, is_teacher, is_omnicompetent, competencies } = props.data;
  const learnedCount = competencies.filter((comp) => comp.owned).length;

  return (
    <Section
      title="Skill Competencies"
      buttons={
        <Box color="label" bold>
          {learnedCount} / {competencies.length} Trained
        </Box>
      }
    >
      <Stack vertical>
        {!!disabled && (
          <Stack.Item>
            <NoticeBox info>
              Skill competencies are currently disabled on this server.
            </NoticeBox>
          </Stack.Item>
        )}
        {!disabled && !!is_omnicompetent && (
          <Stack.Item>
            <NoticeBox success>
              You are omnicompetent and automatically pass all competency
              checks.
            </NoticeBox>
          </Stack.Item>
        )}
        {!disabled && !!is_teacher && (
          <Stack.Item>
            <NoticeBox info>
              You are a Universal Teacher and can print and teach any skill
              book.
            </NoticeBox>
          </Stack.Item>
        )}
        {COMPETENCY_TIERS.map(({ tier, title }) => {
          const entries = competencies.filter((comp) => comp.tier === tier);
          if (entries.length === 0) {
            return null;
          }
          return (
            <Stack.Item key={tier}>
              <Section title={title}>
                <Stack vertical>
                  {entries.map((comp) => {
                    const prerequisites = Array.isArray(comp.prerequisites)
                      ? comp.prerequisites
                      : [];
                    return (
                      <Stack.Item key={comp.id}>
                        <Box
                          p={0.75}
                          style={{
                            border: '1px solid rgba(255, 255, 255, 0.1)',
                            borderRadius: '3px',
                          }}
                        >
                          <Stack align="center" justify="space-between">
                            <Stack.Item>
                              <Box
                                inline
                                bold
                                px={0.75}
                                py={0.2}
                                mr={1}
                                textColor={comp.color}
                                style={{
                                  border: `1px solid ${comp.color}`,
                                  borderRadius: '3px',
                                  fontSize: '0.85em',
                                }}
                              >
                                {comp.tier_name}
                              </Box>
                              <Box inline bold textColor={comp.color}>
                                {comp.name}
                              </Box>
                            </Stack.Item>
                            <Stack.Item>
                              {comp.owned ? (
                                <Box inline bold color="good">
                                  <Icon name="check-circle" mr={0.5} />
                                  Trained
                                </Box>
                              ) : (
                                <Box inline color="grey">
                                  <Icon name="circle" mr={0.5} />
                                  Untrained
                                </Box>
                              )}
                            </Stack.Item>
                          </Stack>
                          <Box color="label" mt={0.5}>
                            {comp.desc}
                          </Box>
                          {!comp.owned && prerequisites.length > 0 && (
                            <Box color="average" mt={0.4} fontSize="0.9em">
                              <Icon name="lock" mr={0.5} />
                              Requires: {prerequisites.join(', ')}
                            </Box>
                          )}
                          {!comp.owned && comp.practice_needed > 0 && (
                            <ProgressBar
                              mt={0.5}
                              value={comp.practice}
                              maxValue={comp.practice_needed}
                              color={comp.color}
                            >
                              Practice: {comp.practice} / {comp.practice_needed}
                            </ProgressBar>
                          )}
                        </Box>
                      </Stack.Item>
                    );
                  })}
                </Stack>
              </Section>
            </Stack.Item>
          );
        })}
      </Stack>
    </Section>
  );
};
