import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';

import type { LibraryConsoleData } from '../types';

export function Print(props) {
  const { act, data } = useBackend<LibraryConsoleData>();
  const {
    bible_name,
    bible_sprite,
    can_print_skill_books,
    deity,
    posters,
    religion,
    skeleton_crew,
    skill_books = [],
    skill_books_disabled,
  } = data;

  const [activeTab, setActiveTab] = useState<'posters' | 'skills'>('posters');
  const [selectedPoster, setSelectedPoster] = useState(posters[0]);
  const [selectedSkillBook, setSelectedSkillBook] = useState(
    skill_books[0]?.id ?? '',
  );

  const effectiveSkillBook =
    selectedSkillBook || skill_books[0]?.id || '';
  const selectedSkillEntry = skill_books.find(
    (entry) => entry.id === effectiveSkillBook,
  );
  const showingSkills = !skill_books_disabled && activeTab === 'skills';

  return (
    <Stack vertical fill>
      {!skill_books_disabled && (
        <Stack.Item>
          <Tabs>
            <Tabs.Tab
              selected={activeTab === 'posters'}
              onClick={() => setActiveTab('posters')}
            >
              Posters &amp; Bible
            </Tabs.Tab>
            <Tabs.Tab
              selected={activeTab === 'skills'}
              onClick={() => setActiveTab('skills')}
            >
              Skill Books
            </Tabs.Tab>
          </Tabs>
        </Stack.Item>
      )}
      {showingSkills ? (
        <>
          {!can_print_skill_books && (
            <Stack.Item>
              <NoticeBox>
                Library authorization is required to print skill manuals.
              </NoticeBox>
            </Stack.Item>
          )}
          {!!skeleton_crew && (
            <Stack.Item>
              <NoticeBox info>
                Skeleton crew protocol: library authorization is waived so
                any crew member can print and self-study skill manuals.
              </NoticeBox>
            </Stack.Item>
          )}
          <Stack.Item grow>
            <Section fill scrollable title="Skill Competency Manuals">
              <Tabs vertical>
                {skill_books.map((book) => {
                  const selected = effectiveSkillBook === book.id;

                  return (
                    <Tabs.Tab
                      className="candystripe"
                      selected={selected}
                      color={selected ? 'good' : undefined}
                      key={book.id}
                      onClick={() => setSelectedSkillBook(book.id)}
                    >
                      <Stack justify="space-between" align="center">
                        <Stack.Item>
                          <Box inline bold textColor={book.color}>
                            {book.name}
                          </Box>{' '}
                          <Box inline color="label">
                            ({book.book_title})
                          </Box>
                        </Stack.Item>
                        <Stack.Item>
                          <Box color="label">{book.tier_name}</Box>
                        </Stack.Item>
                      </Stack>
                    </Tabs.Tab>
                  );
                })}
              </Tabs>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Button
              fluid
              icon="book"
              fontSize="24px"
              lineHeight={2}
              textAlign="center"
              disabled={!can_print_skill_books || !selectedSkillEntry}
              onClick={() =>
                act('print_skill_book', {
                  competency_id: effectiveSkillBook,
                })
              }
            >
              Print Skill Book
            </Button>
          </Stack.Item>
        </>
      ) : (
        <>
          <Stack.Item grow>
            <Stack fill>
              <Stack.Item width="50%">
                <Section fill scrollable>
                  <Tabs vertical>
                    {posters.map((poster) => {
                      const selected = selectedPoster === poster;

                      return (
                        <Tabs.Tab
                          className="candystripe"
                          selected={selected}
                          color={selected && 'good'}
                          key={poster}
                          onClick={() => setSelectedPoster(poster)}
                        >
                          {poster}
                        </Tabs.Tab>
                      );
                    })}
                  </Tabs>
                </Section>
              </Stack.Item>
              <Stack.Item>
                <Stack vertical height="100%">
                  <Stack.Item
                    textAlign="center"
                    fontSize="25px"
                    italic
                    bold
                    textColor="#0b94c4"
                  >
                    {bible_name}
                  </Stack.Item>
                  <Stack.Item
                    textAlign="center"
                    fontSize="22px"
                    textColor="purple"
                  >
                    In the Name of {deity}
                  </Stack.Item>
                  <Stack.Item
                    textAlign="center"
                    fontSize="22px"
                    textColor="purple"
                  >
                    For the Sake of {religion}
                  </Stack.Item>
                  <Stack.Item align="center">
                    <Box className={classes(['bibles224x224', bible_sprite])} />
                  </Stack.Item>
                </Stack>
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Item>
            <Stack justify="space-between">
              <Stack.Item grow>
                <Button
                  fluid
                  icon="scroll"
                  fontSize="30px"
                  lineHeight={2}
                  textAlign="center"
                  onClick={() =>
                    act('print_poster', {
                      poster_name: selectedPoster,
                    })
                  }
                >
                  Poster
                </Button>
              </Stack.Item>
              <Stack.Item grow>
                <Button
                  fluid
                  icon="cross"
                  fontSize="30px"
                  lineHeight={2}
                  textAlign="center"
                  onClick={() => act('print_bible')}
                >
                  Bible
                </Button>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </>
      )}
    </Stack>
  );
}
