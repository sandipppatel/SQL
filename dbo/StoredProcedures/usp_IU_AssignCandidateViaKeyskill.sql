
CREATE PROCEDURE [usp_IU_AssignCandidateViaKeyskill]
-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 06-02-2019
	-- Description	: Inserts data into CandidateKeySkillViewLog under ViewLog 10096
	-- Parameters	: Exec [usp_IU_AssignCandidateViaKeyskill] 1,1
						
-- =============================================

------------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                            28-Feb-2024					  Kruti tur                     Removed IF (NOT EXISTS condition
------------------------------------------------------------------------------------------------------

	@CandidateID int = 0 
   ,@SubmitedTo int  = 0
   ,@InternalExternal varchar(50) = null
   ,@ClientID int = 0
   ,@UserID int  = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	declare @ID int = 0
	--IF (NOT EXISTS (SELECT 1 FROM CandidateKeySkillViewLog WHERE SubmittedTo = @SubmitedTo and CandidateId = @CandidateID))
	--BEGIN
  		INSERT INTO [CandidateKeySkillViewLog]
		( 
  			   [CandidateId]
			  ,[KeySkillDate]
			  ,[SubmittedTo]
			  ,[KeySkillPushDate]
			  ,[InternalExternal]
			  ,[ClientId]
			  ,[CreatedDate]
			  ,[CreatedBy]
			  )
			VALUES 
			(
			   @CandidateID
			  ,GETDATE()
			  ,@SubmitedTo
			  ,GETDATE()
			  ,@InternalExternal
			  ,@ClientID
			  ,GETDATE()
			  ,@UserID
			)
     SET @ID = IDENT_CURRENT('CandidateKeySkillViewLog')
	 --END
	 SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 

		END CATCH;
END

GO

