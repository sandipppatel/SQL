


CREATE PROCEDURE [Beta_usp_IU_ContractTypeMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/13/2017
-- Description	: Insert/update dbo.ContractTypeMaster
-- Parameters	: Exec [usp_IU_ContractTypeMaster] 1, 'test' 
						/*Parameters will pass soon*/
-- Select * from ContractTypeMaster					
-- =============================================
-- Parameters for ContractTypeMaster Table   
 @ContractTypeID int =0 
,@ContractTypeText varchar(50) = NULL
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.ContractTypeMaster  Table    ---- */
			IF( @ContractTypeID=0 OR
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.ContractTypeMaster WITH(NOLOCK)
						WHERE ContractTypeID = @ContractTypeID
					)
				) 
				BEGIN   ------------  Insert 
					INSERT INTO [dbo].[ContractTypeMaster]([ContractTypeText],CompanyID)
						VALUES( RTRIM(LTRIM(@ContractTypeText)),@CompanyID)
						
					SET @ID = IDENT_CURRENT('ContractTypeMaster')							   
				END
			ELSE
				BEGIN
					UPDATE [dbo].[ContractTypeMaster]
						SET ContractTypeText =  RTRIM(LTRIM(@ContractTypeText))
						,CompanyID=@CompanyID
					WHERE ContractTypeID= @ContractTypeID
					
					SET @ID = @ContractTypeID
				END	
		SELECT @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

