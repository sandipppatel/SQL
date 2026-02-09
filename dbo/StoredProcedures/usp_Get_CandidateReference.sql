CREATE PROCEDURE [usp_Get_CandidateReference] 
/*
Author		:	Nikita
Created ON.	:	08/10/2015
Description :	References for individual candidate
Parameter	:	exec [usp_Get_CandidateReference] @CandidateID=97
   exec [usp_Get_CandidateReference] @CandidateRefID=429
*/
 @CandidateID INT = 0
 ,@CandidateRefID int=0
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
	IF(@CandidateRefID<>0)
	BEGIN
	  Select  CandidateRefID 
			 ,ContactPerson
			 ,RefFromCompany
			 ,Designation
			 ,ContactNumber
			 ,ExtensionNumber
			 ,RefEmail
			 ,YearsKnown
			 ,IsRefChecked
			 ,RefTypeID
			 ,RefNotes
			 ,CandidateID
		from CandidateReference 
			where CandidateRefID=@CandidateRefID
	END						


		
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

