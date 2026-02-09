


CREATE PROCEDURE [Beta_usp_IU_CostPerHireType]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 05-26-2020
-- Description	: Insert or update Cost Per Hire Type
-- =============================================

 
@CostPerHireTypeID int = 0
,@CostPerHireTypeText varchar(250)
,@CostTypeID int = 0
,@companyID tinyint = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
		IF (@CostPerHireTypeID =0 or NOT EXISTS (SELECT 1 FROM CostPerHireType WHERE CostPerHireTypeID = @CostPerHireTypeID))
			BEGIN
				INSERT INTO [dbo].CostPerHireType (
								CostPerHireTypeText
								,CompanyID
								,CostTypeID														
					)
				VALUES (
								@CostPerHireTypeText								
								,@CompanyID
								,@CostTypeID															
					)

				SET @ID = IDENT_CURRENT('CostPerHireType')
			END
		ELSE
			BEGIN
				UPDATE [dbo].CostPerHireType
				SET  CostPerHireTypeText = @CostPerHireTypeText								
								,CompanyID = @CompanyID
								,CostTypeID=@CostTypeID								
				WHERE CostPerHireTypeID = @CostPerHireTypeID

				SET @ID = @CostPerHireTypeID
			END
		
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

