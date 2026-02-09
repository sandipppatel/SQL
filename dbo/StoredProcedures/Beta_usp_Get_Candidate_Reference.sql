

CREATE PROCEDURE [Beta_usp_Get_Candidate_Reference] 
--==================================================
	--Author		:	Haresh Kyada
	--Created ON.	:	28/11/2017
	--Description :	References for individual candidate
	--Parameter	:	exec [usp_Get_Candidate_Reference] @CandidateID=97	
--==================================================
 @CandidateRefID int=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
			SELECT  cref.CandidateRefID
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
				,cref.CompanyID					
			FROM CandidateReference cref WITH (NOLOCK)
				LEFT OUTER JOIN RefTypeMaster rtm WITH (NOLOCK) 
					ON rtm.RefTypeID=cref.RefTypeID
			WHERE cref.CandidateRefID=@CandidateRefID			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

