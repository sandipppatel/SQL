CREATE PROCEDURE [Beta_usp_IU_IndustryTypeMaster]
-- =============================================
-- Author		: Drashti patel	
-- Create date	: 11/20/2024
-- Description	: Insert/update dbo.IndustryTypeMaster
-- Parameters	: Exec [usp_IU_IndustryTypeMaster] @IndustryTypeID = 1, @IndustryTypeName = 'Test'
-- =============================================
-- Parameters for IntensityType Table   
 @IndustryTypeID INT =0 
,@IndustryTypeName VARCHAR(100) = NULL
,@IsActive BIT =1
,@ModifiedBy INT = 0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
			/* ----- Insert into dbo.IndustryTypeMaster  Table    ---- */
			IF( 
				NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.IndustryTypeMaster WITH(NOLOCK)
						WHERE IndustryTypeID = @IndustryTypeID or IndustryTypeName = @IndustryTypeName 
					)
				) 
				BEGIN   ------------  Insert 
						INSERT INTO [dbo].[IndustryTypeMaster]
						       ([IndustryTypeName]
						       ,[IsActive]
						       ,[CreatedBy]
						       ,[CreatedDate]
						       ,[CompanyID])
						 VALUES
						       (@IndustryTypeName
						       ,@IsActive
						       ,@ModifiedBy
						       ,GETDATE()
						       ,@CompanyID)
						
						SET @ID = IDENT_CURRENT('IndustryTypeMaster')
							   
				END
			ELSE
				BEGIN
							UPDATE [dbo].[IndustryTypeMaster]
							  SET [IndustryTypeName] = @IndustryTypeName
								 ,[IsActive] = @IsActive
							     ,[ModifiedBy] = @ModifiedBy
							     ,[ModifiedDate] = GETDATE()
							     ,[CompanyID] = @CompanyID
							WHERE IndustryTypeID = @IndustryTypeID
							 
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

