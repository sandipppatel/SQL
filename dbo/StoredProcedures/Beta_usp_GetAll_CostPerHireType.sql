



CREATE PROCEDURE [Beta_usp_GetAll_CostPerHireType]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 22-APR-2020
-- Description	: Get All CostPerHireType
-- =============================================
 
 @TypeID INT=0
 ,@CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT CostPerHireTypeID
				,CostPerHireTypeText
		FROM CostPerHireType WITH(NOLOCK)
		WHERE CompanyID = @CompanyID AND CostTypeID = @TypeID
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

