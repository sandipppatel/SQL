
CREATE PROCEDURE [Usp_ClientPortal_IU_TenantFooter]
-- =============================================
-- Author:		suchit khunt
-- Create date: 20 12 2023
-- Description:	iu tenant footer
-- ============================================= 
@TenantMasterId AS int = NULL,
@Footer AS nvarchar(max) = NULL, 
@UserId AS int= NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 IF EXISTS (SELECT TOP 1 * FROM TenantFooter WITH(NOLOCK) WHERE TenantMasterId = @TenantMasterId)
			BEGIN 
				UPDATE [dbo].[TenantFooter]
				   SET [Footer] = @Footer
				      ,[UpdatedDate] = GETDATE()
				      ,[UpdatedBy] = @UserId
				 WHERE TenantMasterId = @TenantMasterId;
			END;
		ELSE
			BEGIN  
				INSERT INTO [dbo].[TenantFooter] 
				           ([TenantMasterId]
				           ,[Footer]
				           ,[CreatedDate]
				           ,[CreatedBy])
				     VALUES
				           (@TenantMasterId 
				           ,@Footer 
				           ,GETDATE()
				           ,@UserId);
			END;

			SELECT @TenantMasterId;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

