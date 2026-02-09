

CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateSpouseInfo]
--================================================
--	Author		: Shailesh Desai
--	Created On	: 27/JAN/2021
--	Description	: Insert Candidate Spouse Info
/*
	Parameters	:exec Beta_Usp_Career_IU_CandidateSpouseInfo 			
*/
--================================================
	@Name varchar(255)=null
	,@DOB varchar(255)=null
	,@SSN varchar(255)=null
	,@CandidatePlanTxnID INT = 0
	,@Gender varchar(250) = null		
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT		
		
				INSERT INTO [dbo].CandidateSpouseInfo
				(
						DependentName
					,DOB
					,SSN
					,CandidatePlanTxnID
					,CreatedDate
					,Gender
				)
				VALUES
				(	@Name
					,@DOB
					,@SSN
					,@CandidatePlanTxnID								
					,GETDATE()
					,@Gender
				)	
										
				SET @ID = IDENT_CURRENT('CandidateSpouseInfo')	

				SELECT @ID									
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0;
	END CATCH;
END

GO

