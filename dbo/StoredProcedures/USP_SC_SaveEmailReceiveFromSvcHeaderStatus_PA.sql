/*
-- =============================================
-- Author:		Prem
-- Create date: 21/04/2025
-- Description:	 To update synced status with svc id
-- Parameters	: EXEC [USP_SC_SaveEmailReceiveFromSvcHeaderStatus_PA]
   @EmailReceiveFromSvcHeaderId = 1, -- Record id
   @EmailReceiveFromSvcID = 1,
  @ErrorText =NULL ;
-- =============================================
*/
CREATE PROCEDURE [dbo].[USP_SC_SaveEmailReceiveFromSvcHeaderStatus_PA]
    @EmailReceiveFromSvcHeaderId INT,
    @EmailReceiveFromSvcID INT = 0,
    @ErrorText VARCHAR(1000) = NULL
AS
BEGIN
    DECLARE @ID INT;

    BEGIN TRAN;

    BEGIN TRY
        IF EXISTS (
            SELECT 1 
            FROM EmailReceiveFromSvcHeader WITH (NOLOCK) 
            WHERE EmailReceiveFromSvcHeaderId = @EmailReceiveFromSvcHeaderId
        )
        BEGIN
            UPDATE EmailReceiveFromSvcHeader
            SET 
                EmailReceiveFromSvcID = @EmailReceiveFromSvcID,
                Synced = 1,
                SyncedOn = GETDATE(),
                ErrorText = @ErrorText
            WHERE EmailReceiveFromSvcHeaderId = @EmailReceiveFromSvcHeaderId;
        END

        COMMIT TRAN;
        SELECT @ID;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;

        DECLARE @error INT, @message VARCHAR(4000);
        SELECT 
            @error = ERROR_NUMBER(), 
            @message = ERROR_MESSAGE();

        INSERT INTO [ErrorLog] (
            [FileName],
            [DateTime],
            [ErrorMessage],
            [UserID],
            [ErrorType],
            [TargetSite],
            [LineNumber],
            [MethodName],
            [ProjectType]
        )
        VALUES (
            ERROR_PROCEDURE(),
            GETDATE(),
            @message,
            NULL,
            @error,
            NULL,
            ERROR_LINE(),
            NULL,
            'SQL'
        );

        RAISERROR('[USP_SC_SaveEmailReceiveFromSvcHeaderStatus_PA]: %d: %s', 16, 1, @error, @message);
    END CATCH
END;

GO

