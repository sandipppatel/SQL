
CREATE PROCEDURE [usp_SC_GetAll_CandidateReference] 
/*
Author		:	Aravindhan
Created ON.	:	08-Jun-2022
Description :	References for individual candidate
Parameter	:	exec [usp_Get_CandidateReference] @CandidateID=868954


   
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

