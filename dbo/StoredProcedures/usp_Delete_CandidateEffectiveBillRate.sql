


CREATE PROCEDURE [usp_Delete_CandidateEffectiveBillRate]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 16-03-2017
-- Description	: Delete dbo.CandidateEffectiveBillRate
-- Parameters	: Exec [usp_Delete_CandidateEffectiveBillRate] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for CandidateEffectiveBillRate table
	@CandidateEffectiveBillRateID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CandidateEffectiveBillRate WITH(NOLOCK)
				WHERE CandidateEffectiveBillRateID = @CandidateEffectiveBillRateID
				)
		BEGIN
			DELETE
			FROM CandidateEffectiveBillRate
			WHERE CandidateEffectiveBillRateID = @CandidateEffectiveBillRateID

			SET @ID = @CandidateEffectiveBillRateID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

