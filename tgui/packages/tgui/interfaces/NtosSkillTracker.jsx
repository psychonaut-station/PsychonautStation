import { useState } from 'react';
import {
  AnimatedNumber,
  BlockQuote,
  Button,
  ProgressBar,
  Section,
  Table,
  Tabs,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';
import { CompetencyOverview } from './common/CompetencyOverview';

export const NtosSkillTracker = (props) => {
  const { data } = useBackend();
  const { competency_data } = data;
  const [tab, setTab] = useState('competencies');
  return (
    <NtosWindow width={500} height={600}>
      <NtosWindow.Content scrollable>
        <Tabs>
          <Tabs.Tab
            icon="graduation-cap"
            selected={tab === 'competencies'}
            onClick={() => setTab('competencies')}
          >
            My Skills
          </Tabs.Tab>
          <Tabs.Tab
            icon="medal"
            selected={tab === 'levels'}
            onClick={() => setTab('levels')}
          >
            Skill Levels
          </Tabs.Tab>
        </Tabs>
        {tab === 'competencies' ? (
          <CompetencyOverview data={competency_data} />
        ) : (
          <SkillLevels />
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};

const SkillLevels = (props) => {
  const { act, data } = useBackend();
  const { skills = [] } = data;
  return (
    <Section title="Skill Tracker">
      {skills.map((skill, idx) => (
        <Section key={idx} level={2} title={skill.name}>
          <BlockQuote>{skill.desc}</BlockQuote>
          <Section>
            <Table>
              <Table.Row header>
                <Table.Cell textAlign="center" collapsing>
                  Level
                </Table.Cell>
                <Table.Cell textAlign="center">Level Progress</Table.Cell>
                <Table.Cell textAlign="center">Overall Progress</Table.Cell>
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
                      onClick={() => act('PRG_reward', { skill: skill.name })}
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
  );
};
