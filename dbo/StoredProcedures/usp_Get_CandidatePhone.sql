

CREATE PROCEDURE [usp_Get_CandidatePhone] 
/*
Author		:	HARESH KYADA
Created ON.	:	02/19/2016
Description :	GET CANDIDATE PHONE
Parameter	:	exec [usp_Get_CandidatePhone] 943424 */
 @CandidateID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@CandidateID <> 0)			
			BEGIN
				SELECT 'PhoneNumber' as PhoneType
				,Home=stuff(stuff(CM.Home, 4, 0, '-'), 8, 0, '-')
				,Work=stuff(stuff(CM.Work, 4, 0, '-'), 8, 0, '-')
				,Mobile=stuff(stuff(CM.Mobile, 4, 0, '-'), 8, 0, '-')
				,Fax=stuff(stuff(CM.Fax, 4, 0, '-'), 8, 0, '-')
				--,Other=stuff(stuff(CM.OtherPhoneNumber, 4, 0, '-'), 8, 0, '-')
				 FROM CandidateMaster CM WITH (NOLOCK) 
					WHERE CandidateID=@CandidateID
					
			END
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

