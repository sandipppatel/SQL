
CREATE PROCEDURE [Beta_usp_IU_UpdateCareerBuilderAccountMaster]
-- =============================================
-- Author		: Kruti Tur
-- Create date	: 07-09-2023
-- Description	: Insert/update dbo.CareerBuilderAccountMaster
-- Parameters	: Exec [Beta_usp_IU_UpdateCareerBuilderAccountMaster] 					
-- =============================================
-- Parameters for CareerBuilderAccountMaster Table   
 @CareerBuilderAccountID int =0 
 ,@isActive bit=0
 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
		
					UPDATE [dbo].CareerBuilderAccountMaster
					   set
							IsActive= @isActive
							,ModifiedDate = GETDATE()
					 WHERE CareerBuilderAccountID= @CareerBuilderAccountID
					 SET @ID = @CareerBuilderAccountID
			
     
			SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

