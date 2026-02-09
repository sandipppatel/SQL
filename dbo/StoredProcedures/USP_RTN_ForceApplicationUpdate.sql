

CREATE PROCEDURE [USP_RTN_ForceApplicationUpdate] 
-- =============================================
-- Author:		<Sandip Patel>
-- Create date: <15/02/2018>
-- Description:	<Get data for checking Application Force Update>
-- =============================================
	
@ProductId INT = 0
AS
    BEGIN TRY
        BEGIN TRANSACTION;
        BEGIN
            SELECT TOP 1 [AppUpdateId],
                         [ProductId],
                         [app_version],
                         [version_code],
                         [IsMajorUpdate],
                         [CreatedDate],
                         [ModifiedDate],
                         [UpdateDetail]
            FROM ApplicationUpdate
            WHERE ProductId = @ProductId
            ORDER BY AppUpdateId DESC;
        END;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SELECT 'Error Message' [Message];
        EXEC uspErrorHandling;
    END CATCH;

GO

