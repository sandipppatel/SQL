

CREATE PROCEDURE [Usp_SC_App_Jobseeker_Get_TimeCardEntry]  
/*  
Author       :   Chirag Mankani  
Created ON.  :   15-march-2024  
Description  :   Store Candidate Punch.  
Parameter    :   EXEC [Usp_SC_App_Jobseeker_Get_TimeCardEntry] @TimecardID = 2265,@PunchDate='2024-03-13',@TimeZone ='India Standard Time'  
 EXEC [Usp_SC_App_Jobseeker_Get_TimeCardEntry] @TimecardID = 2265,@PunchDate='2024-03-14',@TimeZone ='India Standard Time'  
*/  
    @TimecardID INT,  
    @PunchDate DATETIME = NULL,  
    @TimeZone VARCHAR(50) = ''  
AS  
BEGIN  
    SET NOCOUNT ON;  
    BEGIN TRY  
        DECLARE @TimeZoneID INT;  
        SELECT @TimeZoneID = Id FROM Timezone WITH (NOLOCK) WHERE Identifier = @TimeZone;  
  
        -- Find the clock out entry for the specified day  
        DECLARE @NextDayClockOut DATETIME;  
        SELECT @NextDayClockOut = MIN(MPT.PunchDateTime)  
        FROM MemberPunchTxn MPT WITH (NOLOCK)  
        WHERE MPT.TimecardID = @TimecardID  
        AND MPT.PunchTypeID = 6 -- Clock Out  
        AND CONVERT(DATE, [dbo].[UDF_ConvertUtcToLocalByTimezoneId] (@TimeZoneID, MPT.PunchDateTime)) = DATEADD(DAY, 1, CONVERT(DATE, @PunchDate));  
  
        -- Fetching specific columns from CandidatePunchTxn table with NOLOCK hint  
        SELECT MPT.MemberPunchTxnID,  
            MPT.PunchTypeID,  
            PT.PunchTypeText,  
            [dbo].[UDF_ConvertUtcToLocalByTimezoneId] (@TimeZoneID, MPT.PunchDateTime) AS PunchDateTime,  
            MPT.PunchDateTime AS PunchDateTimeUTC,  
            MPT.PunchSourceName,  
            MPT.PunchedByRangameCare,  
            MPT.Notes,  
            MPT.TimecardID  
        FROM MemberPunchTxn MPT WITH (NOLOCK)  
        INNER JOIN PunchTypeMaster PT WITH (NOLOCK) ON MPT.PunchTypeID = PT.PunchTypeID  
        WHERE MPT.TimecardID = @TimecardID  
        AND (  
            -- Entries for the specified date  
            CONVERT(DATE, [dbo].[UDF_ConvertUtcToLocalByTimezoneId] (@TimeZoneID, MPT.PunchDateTime)) = CONVERT(DATE, @PunchDate)  
            OR  
            -- Entries for the next day if applicable  
            (  
                @NextDayClockOut IS NOT NULL  
                AND CONVERT(DATE, [dbo].[UDF_ConvertUtcToLocalByTimezoneId] (@TimeZoneID, MPT.PunchDateTime)) = DATEADD(DAY, 1, CONVERT(DATE, @PunchDate))  
                AND MPT.PunchDateTime <= @NextDayClockOut  
            )  
        );  
  
        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
        -- Handle your error here  
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 215);  
        EXEC uspErrorHandling;  
    END CATCH;  
END;

GO

