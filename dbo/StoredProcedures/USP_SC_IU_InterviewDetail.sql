  
  
CREATE PROCEDURE [USP_SC_IU_InterviewDetail]  
  
/*  
Author  : Sunil Patel  
Created On : 20th May 2022  
Description : Insert Records into Interview Detail Table.  
Parameters : EXEC  [dbo].[USP_SC_IU_InterviewDetail]  
      
*/  
  
--@InterviewDetailID INT = 0,  
@InterviewID INT = 0,  
@MeetingName VARCHAR(250)=NULL,  
@InterviewAppeal INT = 0,  
@InterviewType INT = 0,  
@InterviewDateTime DATETIME = NULL, -- check for Not Null  
@InterviewResultID INT = 0,  
@Notes VARCHAR(MAX) = NULL,  
@UserID INT = 0,  
@VideoLink VARCHAR(1000) = NULL,  
@Duration VARCHAR(20) = NULL,  
@ClientHiringManagerID INT = NULL,  
@TimeZoneId AS INT = 0,  
@InterviewMeetingPurposeID INT =NULL,  
 @CompanyID INT = 1,
@InterviewDetailID INT OUTPUT  
AS  
BEGIN  
 BEGIN TRY  
  
  DECLARE @IDT AS DATETIME;   
  ---- Convert date-time to EST timezone  
  SET @IDT = [DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @InterviewDateTime, 111))));  
  --SET @IST = FORMAT([DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @InterviewDateTime, 111) + ' ' + @InterviewStartTime))), 'hh:mm tt', 'en-US');  
  --SET @IET = FORMAT([DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @InterviewDateTime, 111) + ' ' + @InterviewEndTime))), 'hh:mm tt', 'en-US');  
  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON;  
    
   IF (@InterviewDateTime IS NOT NULL)  
   BEGIN  
    INSERT INTO [dbo].InterviewDetail (InterviewID,MeetingName,      
    InterviewAppeal,  
    InterviewType,  
    InterviewDateTime,      
    Notes,      
    InterviewResultID,      
    UserID,      
    VideoUrl,  
    Duration,      
    TimeZoneId,  
    ClientHiringManagerID,InterviewMeetingPurposeID,
	CompanyID)  
     VALUES (@InterviewID,@MeetingName, @InterviewAppeal, @InterviewType, @IDT,  @Notes, @InterviewResultID,@UserID,@VideoLink,@Duration, @TimeZoneId,@ClientHiringManagerID,@InterviewMeetingPurposeID,@CompanyID);  
      
    SET @InterviewDetailID = IDENT_CURRENT('InterviewDetail');     
   END;  
    
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
 END CATCH;  
END;

GO

