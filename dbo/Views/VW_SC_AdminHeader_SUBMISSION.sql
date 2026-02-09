CREATE VIEW [dbo].[VW_SC_AdminHeader_SUBMISSION]    
AS    
SELECT DISTINCT MS.MultipleSelectionID, S.RequirementID, UM.UserID, MS.ActionTaken, SM.SubmissionStatus, SS.ActionID, MS.ActionTakenDate    
FROM            dbo.Selection AS S WITH (NOLOCK) INNER JOIN    
                         dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID INNER JOIN    
                         dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID INNER JOIN    
                         dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID INNER JOIN    
                         dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID INNER JOIN    
                         dbo.UserMaster AS UM WITH (NOLOCK) ON UM.UserID = MS.UserID

GO

