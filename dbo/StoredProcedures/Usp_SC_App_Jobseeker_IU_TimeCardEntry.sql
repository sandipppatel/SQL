
CREATE PROCEDURE [Usp_SC_App_Jobseeker_IU_TimeCardEntry] 
/*  
Author       :   Toseef    
Created ON.  :   21-Mar-2024  
Description  :   Store Member Punch  
Parameter    :   EXEC [Usp_SC_App_Jobseeker_IU_TimeCardEntry] @TimecardID = 2265, @PunchTypeID = 1,@PunchDateTime = '2024-03-20 23:30:42', @DevicePlatform = 'SQL', @TimeZone= 'India Standard Time'  
*/  
    @TimecardID INT,  
    @PunchTypeID INT,  
    @PunchDateTime DATETIME = NULL,  
    @DevicePlatform VARCHAR(50) = '',  
    @TimeZone VARCHAR(50) = ''  
AS  
BEGIN  
    SET NOCOUNT ON;  
    DECLARE @TimeZoneId INT  
    SELECT @TimeZoneId = Id FROM Timezone WITH (NOLOCK) WHERE Identifier = @TimeZone;  
  
    -- Setting default value for @PunchDateTime if it's NULL  
    IF @PunchDateTime IS NULL  
    BEGIN  
        SET @PunchDateTime = GETUTCDATE();  
    END  
  
    BEGIN TRY  
        BEGIN TRANSACTION;  
  
        INSERT INTO MemberPunchTxn(TimecardID, PunchTypeID, PunchDateTime, PunchSourceName, TimeZoneID)  
                VALUES (@TimecardID, @PunchTypeID, @PunchDateTime, @DevicePlatform, @TimeZoneId);  
  
        -- Committing transaction if successful  
        COMMIT TRANSACTION;  
  
        DECLARE @Status BIT = 1;  
        SELECT @Status as [Status], 'Entry successfully saved.' AS [Message];  
               
        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
        -- Rolling back transaction in case of error  
        IF @@TRANCOUNT > 0  
            ROLLBACK TRANSACTION;  
          
        -- Handle your error here  
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 215);  
        EXEC uspErrorHandling;  
    END CATCH;  
END;

GO

