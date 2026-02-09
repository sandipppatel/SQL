
  
  
CREATE VIEW [dbo].[vw_SC_TotalSubmission]  
as           
 SELECT S.RequirementID,COUNT(0)AS TotalSubmission , UM.CompanyID  
      FROM dbo.Selection AS S WITH (NOLOCK)   
       INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
       INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID   
       INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID   
       INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
       INNER JOIN dbo.UserMaster AS UM  WITH (NOLOCK) ON  UM.UserID = Ms.UserID  
      WHERE SS.ActionID = 3          
       AND SM.SubmissionStatus in (2)  
     Group by S.RequirementID, UM.CompanyID

GO

