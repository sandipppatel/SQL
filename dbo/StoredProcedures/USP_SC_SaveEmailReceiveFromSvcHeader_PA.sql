/*
-- =============================================
	--Author		: Prem
	--Created On	: 6/09/2025
	-- Description	: Save EmailReceiveFromSvcHeader with primary email information from exchange
	--Parameters	:
	DECLARE @TodayDate DATETIME = GETDATE();
	EXEC [USP_SC_SaveEmailReceiveFromSvcHeader_PA]
    @MessageID = 'AAMkADNiZGNhNWIzLTNjYjktNGQ5Zi1hMWQ5LWNhNTVjMmQ0ZmNlZABGAAAAAADW-e3W0CXiTbcmXGdjxwiPBwCvOFyH5RxlQoMuznlN92_ZAAAAAAEMAAC754aWHvdoTocULSwj9nbyAAIv4cIRAAA=', -- Exchange data
    @CreatedDateTime = @TodayDate, 
    @InternetMessageId ='<DM6PR11MB349782F51CA308F227E357DFE12D2@DM6PR11MB3497.namprd11.prod.outlook.com>', -- Exchange data
    @HasAttachments = 0, --no attachment
    @UserId = 'c3566d66-b304-4e77-b98e-4b3c5397c42d'; -- Azure user object id
	-- =============================================
*/
CREATE PROCEDURE [dbo].[USP_SC_SaveEmailReceiveFromSvcHeader_PA]
    @MessageID             VARCHAR(MAX),
    @CreatedDateTime       DATETIME,
    @InternetMessageId     NVARCHAR(MAX),
    @HasAttachments        BIT = 0,
    @UserId                UNIQUEIDENTIFIER
AS
BEGIN
    DECLARE @ID INT;

    BEGIN TRAN;

    BEGIN TRY
        IF NOT EXISTS (
            SELECT 1 
            FROM EmailReceiveFromSvcHeader WITH (NOLOCK) 
            WHERE InternalExchangeMessageID = @InternetMessageId
			AND ISNULL(SourceID,1) = 2
        )
        BEGIN 
            INSERT INTO EmailReceiveFromSvcHeader (
                InternalExchangeMessageID,
                MessageID,
                AcceptingMailboxId,
                HasAttachments,
                EmailRecordCreatedOn,
                CreatedOn,
				SourceID
            )
            VALUES (
                @InternetMessageId,
                @MessageID,
                @UserId,
                @HasAttachments,
                @CreatedDateTime,
                GETDATE(),
				2
            );
        END

        COMMIT TRAN;

        SELECT @ID;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;

        DECLARE @Error INT, @Message VARCHAR(4000);
        SELECT 
            @Error = ERROR_NUMBER(), 
            @Message = ERROR_MESSAGE();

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
            @Message,
            NULL,
            @Error,
            NULL,
            ERROR_LINE(),
            NULL,
            'SQL'
        );

        RAISERROR ('SaveEmailReceiveFromSvcHeader: %d: %s', 16, 1, @Error, @Message);
    END CATCH
END;

GO

