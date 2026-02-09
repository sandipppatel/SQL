
CREATE VIEW [dbo].[vw_SC_ReadyToSubmit]  
as         
SELECT Count(0) ReadyToSubmit, s.RequirementID, UM.CompanyID  
     FROM dbo.Selection S WITH (NOLOCK)  
     INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
     INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
     INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
     INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
     INNER JOIN dbo.UserMaster AS UM  WITH (NOLOCK) ON  UM.UserID = Ms.UserID  
     WHERE ss.ActionID = 3  
      AND SM.SubmissionStatus in (1)  
     group by s.RequirementID, UM.CompanyID

GO

