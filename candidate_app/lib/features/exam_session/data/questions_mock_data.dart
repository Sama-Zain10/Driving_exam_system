import '../models/question_model.dart';

class QuestionsMockData {
  QuestionsMockData._();

  static const List<QuestionModel> questions = [
    QuestionModel(
      id: 'q1',
      text: 'You must stop at a red traffic light, even when the road looks empty.',
    ),
    QuestionModel(
      id: 'q2',
      text: 'It is safe to use a mobile phone while driving if you hold it in one hand.',
    ),
    QuestionModel(
      id: 'q3',
      text: 'The driver and all passengers must wear seat belts.',
    ),
    QuestionModel(
      id: 'q4',
      text: 'Overtaking is allowed on a sharp bend with limited visibility.',
    ),
    QuestionModel(
      id: 'q5',
      text: 'A yellow (amber) traffic light means you should prepare to stop.',
    ),
    QuestionModel(
      id: 'q6',
      text: 'You should keep a larger following distance in rainy weather.',
    ),
    QuestionModel(
      id: 'q7',
      text: 'Pedestrians on a zebra crossing must always give way to vehicles.',
    ),
    QuestionModel(
      id: 'q8',
      text: 'Driving under the influence of alcohol slows your reaction time.',
    ),
  ];

  // Mock answer key. In the real app this stays on the server only.
  static const Map<String, bool> answerKey = {
    'q1': true,
    'q2': false,
    'q3': true,
    'q4': false,
    'q5': true,
    'q6': true,
    'q7': false,
    'q8': true,
  };
}