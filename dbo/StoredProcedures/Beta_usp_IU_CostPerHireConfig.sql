

CREATE PROCEDURE [Beta_usp_IU_CostPerHireConfig]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 04-14-2020
-- Description	: Insert or update Cost Per Hire Config
-- =============================================

 @CostPerHireID INT=0
,@CostPerHireTypeID int = 0
,@Year int = 0
,@PeriodTypeID int = 1
,@Amount Numeric(12,2) = 0
,@Comment VARCHAR(max) = NULL
,@CreatedOrModifiedBy int = 0
,@CompanyID tinyint=null
,@CostTypeID int = 0
,@Month int = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@CostPerHireTypeID > 0)
		BEGIN
			IF (@CostPerHireID =0 or NOT EXISTS (SELECT 1 FROM CostPerHireConfig WHERE CostPerHireID = @CostPerHireID))
			BEGIN
				INSERT INTO [dbo].CostPerHireConfig (					
								 CostPerHireTypeID
								,Year
								,PeriodTypeID
								,Amount
								,Comment
								,CreatedBy
								,CreatedDate
								,CompanyID
								,CostTypeID	
								,Month						
					)
				VALUES (
								@CostPerHireTypeID
								,@Year
								,@PeriodTypeID
								,@Amount
								,@Comment
								,@CreatedOrModifiedBy
								,GETDATE()
								,@CompanyID
								,@CostTypeID	
								,@Month						
					)

				SET @ID = IDENT_CURRENT('CostPerHireConfig')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CostPerHireConfig
				SET  CostPerHireTypeID = @CostPerHireTypeID
								,Year = @Year
								,PeriodTypeID = @PeriodTypeID
								,Amount = @Amount
								,Comment = @Comment
								,ModifiedBy = @CreatedOrModifiedBy
								,ModifiedDate = GETDATE()
								,CompanyID = @CompanyID
								,CostTypeID=@CostTypeID
								,Month = @Month
								
				WHERE CostPerHireID = @CostPerHireID

				SET @ID = @CostPerHireID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

