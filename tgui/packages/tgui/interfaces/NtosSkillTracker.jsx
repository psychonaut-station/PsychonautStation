import { useState } from 'react';
import {
  AnimatedNumber,
  BlockQuote,
  Box,
  Button,
  ProgressBar,
  Section,
  Table,
  Tabs,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';
import { CompetencyOverview } from './SkillSheet';

export const NtosSkillTracker = (props) => {
  const { act, data } = useBackend();
  const {
    skills = [],
    competencies = [],
    competencies_disabled,
    is_teacher,
    is_omnicompetent,
  } = data;
  const showCompetencies = !competencies_disabled;
  const [tab, setTab] = useState('competencies');
  const skillList = Array.isArray(skills) ? skills : [];
  const competencyList = Array.isArray(competencies) ? competencies : [];
  const learnedCount = competencyList.filter((comp) => comp.owned).length;

  return (
    <NtosWindow width={500} height={600}>
      <NtosWindow.Content scrollable>
        {showCompetencies && (
          <Tabs>
            <Tabs.Tab
              selected={tab === 'competencies'}
              onClick={() => setTab('competencies')}
            >
              Competencies
            </Tabs.Tab>
            <Tabs.Tab
              selected={tab === 'skills'}
              onClick={() => setTab('skills')}
            >
              Experience Skills
            </Tabs.Tab>
          </Tabs>
        )}
        {showCompetencies && tab === 'competencies' ? (
          <Section
            title="Skill Competencies"
            buttons={
              <Box color="label" bold>
                {learnedCount} / {competencyList.length} Learned
              </Box>
            }
          >
            <CompetencyOverview
              competencies={competencyList}
              disabled={competencies_disabled}
              isTeacher={is_teacher}
              isOmnicompetent={is_omnicompetent}
            />
          </Section>
        ) : (
          <Section title="Skill Tracker">
            {skillList.map((skill, idx) => (
              <Section key={idx} level={2} title={skill.name}>
                <BlockQuote>{skill.desc}</BlockQuote>
                <Section>
                  <Table>
                    <Table.Row header>
                      <Table.Cell textAlign="center" collapsing>
                        Level
                      </Table.Cell>
                      <Table.Cell textAlign="center">Level Progress</Table.Cell>
                      <Table.Cell textAlign="center">
                        Overall Progress
                      </Table.Cell>
                    </Table.Row>
                    <Table.Row className="candystripe">
                      <Table.Cell textAlign="center" collapsing>
                        {skill.lvl_name}
                      </Table.Cell>
                      <Table.Cell textAlign="center">
                        {skill.progress_percent ? (
                          <ProgressBar
                            value={skill.progress_percent}
                            ranges={{
                              good: [0.75, 1.0],
                            }}
                          >
                            <AnimatedNumber
                              value={Math.round(skill.progress_percent * 100)}
                            />
                            %
                          </ProgressBar>
                        ) : (
                          '—'
                        )}
                      </Table.Cell>
                      <Table.Cell textAlign="center">
                        {skill.overall_percent ? (
                          <ProgressBar
                            value={skill.overall_percent}
                            ranges={{
                              good: [0.75, 1.0],
                            }}
                          >
                            <AnimatedNumber
                              value={Math.round(skill.overall_percent * 100)}
                            />
                            %
                          </ProgressBar>
                        ) : (
                          '—'
                        )}
                      </Table.Cell>
                    </Table.Row>
                    {!!skill.reward && (
                      <Table.Row className="candystripe">
                        <Table.Cell textAlign="center" colSpan={3}>
                          <Button
                            icon="trophy"
                            style={{ margin: '8px' }}
                            onClick={() =>
                              act('PRG_reward', { skill: skill.name })
                            }
                          >
                            Contact the Professional {skill.title} Association
                          </Button>
                        </Table.Cell>
                      </Table.Row>
                    )}
                  </Table>
                </Section>
              </Section>
            ))}
          </Section>
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};
