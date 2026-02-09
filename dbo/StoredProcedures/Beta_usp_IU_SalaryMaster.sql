


CREATE PROCEDURE [Beta_usp_IU_SalaryMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 01-MAy-2020
-- Description	: Insert or update Salary Master
-- =============================================

 @SalaryID INT=0
,@RoleID int = 0
,@Year int = 0
,@Amount Numeric(12,2) = 0
,@CreatedOrModifiedBy int = 0
,@CompanyID tinyint=null
                                           

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
			IF (@SalaryID = 0 or NOT EXISTS (SELECT 1 FROM RoleWiseSalaryMaster WHERE SalaryID = @SalaryID))
			BEGIN
				INSERT INTO [dbo].RoleWiseSalaryMaster (					
								 RoleID
								 ,Year
								 ,Amount
								,CreatedBy
								,CreatedDate
								,CompanyID								
					)
				VALUES (
								@RoleID
								,@Year
								,@Amount
								,@CreatedOrModifiedBy
								,GETDATE()
								,@CompanyID								
					)

				SET @ID = IDENT_CURRENT('RoleWiseSalaryMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].RoleWiseSalaryMaster
				SET  RoleID = @RoleID
								,Year = @Year								
								,Amount = @Amount								
								,ModifiedBy = @CreatedOrModifiedBy
								,ModifiedDate = GETDATE()
								,CompanyID = @CompanyID
																
				WHERE SalaryID = @SalaryID

				SET @ID = @SalaryID
			END
		
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

