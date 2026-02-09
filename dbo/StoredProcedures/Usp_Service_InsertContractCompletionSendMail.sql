CREATE PROCEDURE [Usp_Service_InsertContractCompletionSendMail] 
/*
	Author		:	Haresh 
	Created date:	28-Aug-2014
	Description	:	Insert the record of Contract completion sent mail....
 	Parameters	:	Exec [Usp_Service_InsertContractCompletionSendMail]   NULL,NULL
*/
	@RequirementID int
	,@CandidateID int
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		BEGIN
			INSERT INTO ContractCompletionSendMail(
				RequirementID
				,CandidateID
				,IsMailSend
				,MailSendDate
				)
			VALUES (
				@RequirementID
				,@CandidateID
				,1
				,GetDate()
				)
		END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

