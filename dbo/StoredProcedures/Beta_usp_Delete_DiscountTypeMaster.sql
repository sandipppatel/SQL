


CREATE PROCEDURE [Beta_usp_Delete_DiscountTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.DiscountTypeMaster
	-- Parameters	: Exec [usp_Delete_DiscountTypeMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for DiscountTypeMaster Table 
	@CompanyID tinyint=1
	,@DiscountTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM DiscountTypeMaster WITH(NOLOCK)
				WHERE DiscountTypeID = @DiscountTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM DiscountTypeMaster
			WHERE DiscountTypeID = @DiscountTypeID AND CompanyID=@CompanyID

			SET @ID = @DiscountTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

