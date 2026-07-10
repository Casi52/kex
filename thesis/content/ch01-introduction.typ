#import "../setup.typ": *

= Introduction <intro>

Technology is advancing at a rate faster than ever, and one of the main focuses is that of @ai. The amount of progress made in the last few years is staggering, but it has come at a cost. According to #cite(<fei2023>, form: "prose"), training such advanced algorithms can be extremely expensive in terms of energy and water. It is therefore of the utmost importance that such training is done in an efficient manner, to minimize the energy, water and especially time that is wasted. Today, there exists a plethora of fundamentally different AI training methods which all have their own advantages and disadvantages. Two of these methods are @ga:pl, as well as Q-Learning, a subset of @ml.

By utilising a hybrid approach with both Q-Learning and @ga, we hope to be able to improve the efficiency of the training phase of the @ai by combining the methods in a way that utilises their respective advantages. The different ways of combining them that we try will be rigorously tested to determine whether they provide any meaningful advantage. This advantage is then compared to the extra work put into developing such a hybrid approach to reach an overall conclusion as to whether or not combining them is worthwhile.

== Objective and Motivation
We believe there exists a research gap that our project could fill. We want to provide hard evidence whether or not the hybrid approaches of @ga and Q-Learning in a controlled setting would be efficient or not. This would serve as the foundation for future research which would focus on the better performing approach. Thus, the aim of our research is to prove not only how much more or less effective a hybrid approach could be, but also which of our tested approaches our worth investigating further and which are not.

== Scope and Limitations
Our research will investigate the performance of specifically the two previously mentioned hybrid approaches in one specific testing suite. We hope this will be enough to indicate what approaches show promise. However, limiting ourselves to the setting of a single testing environment could potentially mean that the results aren't necessarily indicative of the performance of the approaches in all imaginable scenarios. Proving the performance difference of the approaches in multiple real-world applications is beyond the scope of this project, but we hope it will still provide useful information on which approach to research more deeply.

== Research Question
Given an equal environment-step budget on deterministic 15x15 grid mazes, do sequential @ga -> Q-Learning and Q-Learning -> @ga hybrids outperform standalone tabular Q-Learning and standalone genetic algorithms in final success rate, steps to first training success, and final path optimality?

The main research question can be decomposed into four smaller questions:
1. Which method achieves the highest final deterministic-policy success rate?\ \
2. Does either hybrid direction reduce steps to first training success compared with standalone Q-Learning?\ \
3. Among successful final policies, do hybrids differ in path optimality from standalone Q-Learning?\ \
4. Does the direction of transfer, @ga #sym.arrow Q-Learning versus Q-Learning #sym.arrow @ga, matter?

== Thesis Outline
Chapter 2 presents the theoretical background required for the study, including machine learning, reinforcement learning, Q-Learning, genetic algorithms, breadth-first search, and Markov decision processes. It also discusses related work concerning combinations of reinforcement learning and evolutionary algorithms.

Chapter 3 describes the methodology and implementation of the study. It presents the grid-maze environment, maze-generation procedure, experimental budget, evaluation metrics, and the standalone and hybrid learning methods. The chapter also discusses the design rationale, validity considerations, limitations, reproducibility measures, and implementation details.

Chapter 4 presents the experimental results. It reports the performance of the investigated methods in terms of final success rate, learning progress, path quality, hybrid handoff performance, and runtime.

Chapter 5 discusses the results in relation to the research question and previous work. It also examines weaknesses in the experimental design, the contribution of the study, ethical and sustainability considerations, and the use of generative artificial intelligence during the project.

Finally, Chapter 6 summarizes the main conclusions of the study and presents possible directions for future work.