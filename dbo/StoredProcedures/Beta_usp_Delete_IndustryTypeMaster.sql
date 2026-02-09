CREATE PROCEDURE [Beta_usp_Delete_IndustryTypeMaster]
-- =============================================
	-- Author		: Drashti Patel
	-- Create date	: 20-11-2024
	-- Description	: Delete dbo.IndustryTypeMaster
	-- Parameters	: Exec [usp_Delete_IndustryTypeMaster] 1,
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for IndustryTypeMaster Table 

	 @IndustryTypeID INT = 0 
	,@ModifiedBy INT = 0
	,@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IndustryTypeMaster WITH(NOLOCK)
				WHERE IndustryTypeID = @IndustryTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			UPDATE [dbo].[IndustryTypeMaster]
			SET [IsActive] = 0
			   ,[ModifiedBy] = @ModifiedBy
			   ,[ModifiedDate] = GETDATE()
			WHERE IndustryTypeID = @IndustryTypeID AND CompanyID=@CompanyID

			SET @ID = @IndustryTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

