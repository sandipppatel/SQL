 

CREATE PROCEDURE [Usp_SC_IU_TenantTemplateLayoutTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 14-07-2021
-- =============================================
@TenantTemplateLayoutTxnId AS INT = 0,
@TenantMasterId AS INT = 0,
@Layout AS NVARCHAR(MAX) = '',
@IsActive AS BIT = null,
@Title AS NVARCHAR(1024) = ''
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	IF NOT EXISTS (SELECT TOP 1 * FROM TenantTemplateLayoutTxn TTL WITH(NOLOCK) WHERE TTL.TenantTemplateLayoutTxnId = @TenantTemplateLayoutTxnId)
	BEGIN
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[TenantTemplateLayoutTxn]
           ([TenantMasterId]
		   ,[Title]
           ,[Layout]
           ,[IsActive])
		VALUES
           (@TenantMasterId
		   ,@Title
           ,@Layout
           ,@IsActive)	 
		COMMIT TRANSACTION; 
		SET @TenantTemplateLayoutTxnId = IDENT_CURRENT('TenantTemplateLayoutTxn');
	END;
	ELSE
	BEGIN
		BEGIN TRANSACTION;
		UPDATE [dbo].[TenantTemplateLayoutTxn]
		SET [TenantMasterId] = @TenantMasterId
		,[Title] = @Title
		   ,[Layout] = @Layout
			,[IsActive] = @IsActive
		WHERE TenantTemplateLayoutTxnId = @TenantTemplateLayoutTxnId
		COMMIT TRANSACTION;
	END;
	SELECT @TenantTemplateLayoutTxnId;	
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

