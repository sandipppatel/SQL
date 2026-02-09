

CREATE PROCEDURE [Beta_usp_Delete_SurveyInputTypes]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 26-12-2016
-- Description	: Delete dbo.SurveyInputTypes
-- Parameters	: Exec [usp_Delete_SurveyInputTypes] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)

--Modified BY : Sweta Rana
--Reason: Add CompanyID						
-- =============================================
 -- Parameters for SurveyInputTypes Table 
	@SurveyInputTypeID INT = 0 ,
	@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SurveyInputTypes WITH(NOLOCK)
				WHERE SurveyInputTypeID = @SurveyInputTypeID  and CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM SurveyInputTypes
			WHERE SurveyInputTypeID = @SurveyInputTypeID and CompanyID=@CompanyID

			SET @ID = @SurveyInputTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

