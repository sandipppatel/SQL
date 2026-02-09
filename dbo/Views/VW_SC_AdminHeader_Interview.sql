CREATE VIEW [dbo].[VW_SC_AdminHeader_Interview]    
AS    
SELECT DISTINCT MS.MultipleSelectionID, S.RequirementID, UM.UserID, MS.ActionTaken, SS.ActionID, MS.ActionTakenDate, IM.InterviewResultID    
FROM            dbo.Selection AS S WITH (NOLOCK) INNER JOIN    
                         dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID INNER JOIN    
                         dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID INNER JOIN    
                         dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID INNER JOIN    
                         dbo.InterviewMaster AS IM WITH (NOLOCK) ON IM.InterviewID = IT.InterviewID INNER JOIN    
                         dbo.UserMaster AS UM WITH (NOLOCK) ON UM.UserID = MS.UserID    
WHERE        (SS.ActionID = 5) AND (MS.ActionTaken = 5) AND (MS.ActionTaken NOT IN (8, 9, 10))

GO

