CREATE PROCEDURE [Beta_Usp_Career_Get_UserBySelection]   
  
/*  
Author  : Shailesh Desai  
Created ON. : 11 Sept 2020  
Description : Beta_Usp_Career_Get_UserBySelection  
Parameter : exec [Beta_Usp_Career_Get_UserBySelection] 10952108  
*/  
   
@SelectionID INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
    ;WITH CTE AS (  
             SELECT MS.UserID  
     ,SEL.CandidateID  
     ,RUT.TeamLead  
     ,RUT.AccountManager  
     ,CandidateName = nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),'')   
     ,CM.Email AS CandidateEmail  
     ,CM.Mobile AS PhoneNumber  
     ,SEL.RequirementID
	 ,SEL.CompanyID
             FROM SELECTION SEL WITH (NOLOCK)  
                  LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SEL.SelectionID  
      Left Join RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = SEL.RequirementID  
      Left Join CandidateMaster CM  WITH(NOLOCK) ON CM.CandidateID = SEL.CandidateID  
             WHERE SEL.SelectionID = @SelectionID  
     AND MS.ActionTaken = 1  
     )  
  
   SELECT UserID AS UsersID  
     ,CandidateID  
     ,CandidateName  
     ,CandidateEmail  
     ,PhoneNumber  
     ,RequirementID  
     , FinalUsersID = Convert(varchar(50),UserID) +','+ Convert(varchar(50),TeamLead) +','+  Convert(varchar(50),AccountManager) 
	 ,CompanyID
   FROM CTE  
  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

