

CREATE VIEW [dbo].[Beta_vw_ActiveSubmission]
as
SELECT  Count(0) ActiveSubmission, S.RequirementID
						FROM dbo.Selection S WITH (NOLOCK)
						Inner JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
						INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
						WHERE MS.ActionTaken >= 3 and ss.ActionID>=3 and SS.ActionID NOT in (8,9,10)
							AND SM.SubmissionStatus = 2  	
						 group by S.RequirementID

GO

