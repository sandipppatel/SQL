CREATE PROCEDURE [usp_IU_ContractTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Insert/update dbo.ContractTypeMaster
-- Parameters	: Exec [usp_IU_ContractTypeMaster] 1, 'test' 
						/*Parameters will pass soon*/
-- Select * from ContractTypeMaster					
-- =============================================
-- Parameters for ContractTypeMaster Table   
 @ContractTypeID int =0 
,@ContractTypeText varchar(50) = NULL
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
						INSERT INTO [dbo].[ContractTypeMaster]
							 ([ContractTypeText])
						 VALUES( RTRIM(LTRIM(@ContractTypeText)))
						
						SET @ID = IDENT_CURRENT('ContractTypeMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[ContractTypeMaster]
							   SET ContractTypeText =  RTRIM(LTRIM(@ContractTypeText))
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

