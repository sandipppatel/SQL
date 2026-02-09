
CREATE VIEW [dbo].[vw_SC_ActiveSubmission]  
as  
SELECT  Count(0) ActiveSubmission, S.RequirementID, UM.CompanyID  
      FROM dbo.Selection S WITH (NOLOCK)  
      Inner JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
      INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID  
      INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
      INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
      INNER JOIN dbo.UserMaster AS UM  WITH (NOLOCK) ON  UM.UserID = Ms.UserID  
      WHERE MS.ActionTaken >= 3 and ss.ActionID>=3 and SS.ActionID NOT in (8,9,10)  
       AND SM.SubmissionStatus = 2     
       group by S.RequirementID, UM.CompanyID

GO

