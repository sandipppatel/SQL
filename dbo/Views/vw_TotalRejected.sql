CREATE VIEW [dbo].[vw_TotalRejected]  
as           
 SELECT S.RequirementID,COUNT(0) AS TotalRejected ,UM.CompanyID   
      FROM dbo.Selection AS S WITH (NOLOCK)   
       INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
       INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID   
       INNER JOIN dbo.RejectedMaster AS RJT WITH (NOLOCK) ON RJT.MultipleSelectionID = MS.MultipleSelectionID           
       INNER JOIN dbo.UserMaster AS UM  WITH (NOLOCK) ON  UM.UserID = Ms.UserID       
      WHERE (SS.ActionID = 9)          
     Group by S.RequirementID,UM.CompanyID

GO

