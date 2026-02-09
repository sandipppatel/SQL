CREATE VIEW [dbo].[RequirementSubmission]
With SCHEMABINDING
AS

SELECT RM.RequirementID
	,RM.RequirementCode
	,RM.PositionsOpened
	,RM.Slots
	,(
		SELECT Count(0)
		FROM dbo.Selection S WITH (NOLOCK)
		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		WHERE ss.ActionID >= 3
			AND SS.ActionID NOT IN (
				8
				,9
				)
			AND S.RequirementID = RM.RequirementID
		) AS TotalSubmission
	,(
		SELECT Count(0)
		FROM dbo.Selection S WITH (NOLOCK)
		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
		INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
		INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
		WHERE ss.ActionID = 3
			AND SM.SubmissionStatus = 1
			AND S.RequirementID = RM.RequirementID
		) AS ReadyToSubmit
	,(
		SELECT Count(0)
		FROM dbo.Selection S WITH (NOLOCK)
		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		WHERE ss.ActionID >= 3
			AND SS.ActionID NOT IN (
				8
				,9
				,10
				)
			AND S.SelectionID IN (
				SELECT S.SelectionID
				FROM dbo.Selection S WITH (NOLOCK)
				INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				WHERE MS.ActionTaken >= 3
					AND SM.SubmissionStatus = 2
					AND S.RequirementID = RM.RequirementID
				)
			AND S.RequirementID = RM.RequirementID
		) AS ActiveSubmission
	,CASE 
		WHEN PositionsOpened = 0
			OR PositionsOpened IS NULL
			THEN CASE 
					WHEN Slots = 0
						OR Slots IS NULL
						THEN 1 - (
								SELECT Count(0)
								FROM dbo.Selection S WITH (NOLOCK)
								INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
								WHERE ss.ActionID >= 3
									AND SS.ActionID NOT IN (
										8
										,9
										,10
										)
									AND S.SelectionID IN (
										SELECT S.SelectionID
										FROM dbo.Selection S WITH (NOLOCK)
										INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
										INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
										WHERE MS.ActionTaken >= 3
											AND SM.SubmissionStatus = 2
											AND S.RequirementID = RM.RequirementID
										)
									AND S.RequirementID = RM.RequirementID
								)
					ELSE Slots - (
							SELECT Count(0)
							FROM dbo.Selection S WITH (NOLOCK)
							INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							WHERE ss.ActionID >= 3
								AND SS.ActionID NOT IN (
									8
									,9
									,10
									)
								AND S.SelectionID IN (
									SELECT S.SelectionID
									FROM dbo.Selection S WITH (NOLOCK)
									INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
									INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
									INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
									WHERE MS.ActionTaken >= 3
										AND SM.SubmissionStatus = 2
										AND S.RequirementID = RM.RequirementID
									)
								AND S.RequirementID = RM.RequirementID
							)
					END
		ELSE CASE 
				WHEN Slots = 0
					OR Slots IS NULL
					THEN PositionsOpened - (
							SELECT Count(0)
							FROM dbo.Selection S WITH (NOLOCK)
							INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							WHERE ss.ActionID >= 3
								AND SS.ActionID NOT IN (
									8
									,9
									,10
									)
								AND S.SelectionID IN (
									SELECT S.SelectionID
									FROM dbo.Selection S WITH (NOLOCK)
									INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
									INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
									INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
									WHERE MS.ActionTaken >= 3
										AND SM.SubmissionStatus = 2
										AND S.RequirementID = RM.RequirementID
									)
								AND S.RequirementID = RM.RequirementID
							)
				ELSE (PositionsOpened * Slots) - (
						SELECT Count(0)
						FROM dbo.Selection S WITH (NOLOCK)
						INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						WHERE ss.ActionID >= 3
							AND SS.ActionID NOT IN (
								8
								,9
								,10
								)
							AND S.SelectionID IN (
								SELECT S.SelectionID
								FROM dbo.Selection S WITH (NOLOCK)
								INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
								INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
								INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
								WHERE MS.ActionTaken >= 3
									AND SM.SubmissionStatus = 2
									AND S.RequirementID = RM.RequirementID
								)
							AND S.RequirementID = RM.RequirementID
						)
				END
		END AS RequiredSubmission
FROM dbo.RequirementMaster RM

GO

