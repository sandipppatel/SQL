CREATE PROCEDURE Usp_Cms_IU_ReceivedMessage
    @MessageSid NVARCHAR(50),
    @FromNumber NVARCHAR(20),
    @ToNumber NVARCHAR(20),
    @Body NVARCHAR(MAX) = NULL,
    @FromCountry NVARCHAR(10) = NULL,
    @ToCountry NVARCHAR(10) = NULL,
    @ApiVersion NVARCHAR(10) = NULL,
    @NumMedia INT = 0,
    @MediaUrl NVARCHAR(2083) = NULL,
    @MediaContentType NVARCHAR(100) = NULL
AS  
BEGIN  
 BEGIN TRY  
    SET NOCOUNT ON;
	DECLARE @ID INT

	IF(@Body='STOP')
		BEGIN
			UPDATE Cms_CampaignAudience
			SET IsSubscribedSMS = 0
			WHERE Phone = @FromNumber;
		END


    INSERT INTO Cms_ReceivedMessages (
        MessageSid,
        FromNumber,
        ToNumber,
        Body,
        FromCountry,
        ToCountry,
        ApiVersion,
        NumMedia,
        MediaUrl,
        MediaContentType,
        CreatedAt
    )
    VALUES (
        @MessageSid,
        @FromNumber,
        @ToNumber,
        @Body,
        @FromCountry,
        @ToCountry,
        @ApiVersion,
        @NumMedia,
        @MediaUrl,
        @MediaContentType,
        GETDATE()
    );
	SET @ID = IDENT_CURRENT('Cms_ReceivedMessages')   
	select @ID
END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

