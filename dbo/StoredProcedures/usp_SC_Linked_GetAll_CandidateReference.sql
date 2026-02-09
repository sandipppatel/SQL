CREATE PROCEDURE [dbo].[usp_SC_Linked_GetAll_CandidateReference]   
/*  
Author  : Shilpa Kulkarni  
Created ON. : 08-Jun-2025  
Description : References for individual candidate  
Parameter : exec [usp_SC_Linked_GetAll_CandidateReference] @CandidateID=2789157  
  
  
     
*/  
 @CandidateID INT = 0   
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
 IF(@CandidateID<>0)  
 BEGIN  
  select  cref.CandidateRefID  
    ,CREF.ContactPerson  
    ,CREF.RefFromCompany  
    ,CREF.Designation  
    ,CREF.ContactNumber  
    ,CREF.ExtensionNumber  
    ,CREF.RefEmail  
    ,CREF.YearsKnown  
    ,CREF.IsRefChecked  
    ,CREF.RefTypeID  
    ,CREF.RefNotes  
    ,CREF.CandidateID  
    ,rtm.RefTypeText       
  from CandidateReference cref with (nolock)  
   left outer join RefTypeMaster rtm with (nolock) on rtm.RefTypeID=cref.RefTypeID  
  where cref.CandidateID=@CandidateID   
 END  
    
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

