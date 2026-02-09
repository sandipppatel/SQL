  
CREATE PROCEDURE[Usp_SC_IU_SubscibeScore]        
-- ==========================================================================================        
-- Author:  Jaimin Patel      
-- Create date: 10 Jan 2025        
-- Description: Insert/Update subscribe score entries         
-- ==========================================================================================        
-- Add the parameters for the stored procedure here        
@SubscribeScoreId     INT           = 0,        
@EmailTo              VARCHAR(8000) = NULL,        
@JobScrapingCompanyID INT           = 0,        
@JAIScore             INT           = 0,        
@LAIScore             INT           = 0,        
@NoofJobs             INT           = 0,        
@Time                 VARCHAR(8)    = NULL,        
@Hour                 VARCHAR(2)    = NULL,        
@Minute               VARCHAR(2)    = NULL,        
@Meridian             VARCHAR(2)    = NULL,        
@Timezone             VARCHAR(100)  = NULL,        
@IsActive             BIT           = 1,        
@UserID               INT           = 0,        
@Source               VARCHAR(50)   = 'Direct Employer',        
@IsInstantEmail       BIT           = 0        
AS        
     BEGIN        
         -- SET NOCOUNT ON added to prevent extra result sets from        
         -- interfering with SELECT statements.        
         SET NOCOUNT ON;        
        
         -- Insert statements for procedure here        
         BEGIN TRY        
             BEGIN        
                 DECLARE @pos INT;        
                 DECLARE @len INT, @ID INT= 0;        
                 DECLARE @value VARCHAR(8000);        
                 SET @pos = 0;        
                 SET @len = 0;        
                 SET @EmailTo = @EmailTo+',';        
        
                 --DECLARE @Tm DATETIME = CONVERT(datetime, CONVERT(varchar,CONVERT(date, getdate()))+ ' ' + @Hour +':'+@Minute + ' ' + @Meridian, 0)        
                 --SET @Time = dateadd(hour,-5, @Tm)        
                 --SET @Time = @Tm        
                 --select @Time        
                 SET @Time = CONVERT(VARCHAR, GETDATE());        
                 IF @IsActive = 0        
                    AND @SubscribeScoreId <> 0        
                    AND @EmailTo IS NULL        
                     BEGIN        
                         UPDATE SubscribeScore        
                           SET        
                               IsActive = 0,        
                               ModifiedBy = @UserID,        
                               ModifiedDate = GETDATE()        
                         WHERE SubscribeScoreID = @SubscribeScoreId;        
                     END;        
                 IF @IsActive = 1        
                    AND @SubscribeScoreId <> 0        
                    AND @EmailTo IS NULL        
                     BEGIN        
                         UPDATE SubscribeScore        
                           SET        
                               IsActive = 1,        
                               ModifiedBy = @UserID,        
                               ModifiedDate = GETDATE()        
                         WHERE SubscribeScoreID = @SubscribeScoreId;        
                     END;        
                 WHILE CHARINDEX(',', @EmailTo, @pos+1) > 0        
                     BEGIN        
         DECLARE @Src INT = 0        
                         SET @len = CHARINDEX(',', @EmailTo, @pos+1)-@pos;        
                         SET @value = LTRIM(RTRIM(SUBSTRING(@EmailTo, @pos, @len)));        
     SET @Src = CASE WHEN @Source = 'Direct Employer' THEN 1 WHEN @Source = 'SourcePros' THEN 2 END        
        
                         IF @value <> ''        
                            AND NOT EXISTS        
                         (        
                             SELECT 1        
                             FROM SubscribeScore WITH (NOLOCK)        
                             WHERE JobScrapingCompanyID = @JobScrapingCompanyID        
                                   AND EmailTo = @value        
                         )        
                             BEGIN        
                             INSERT INTO SubscribeScore        
                                 (EmailTo,        
                                  JobScrapingCompanyID,       
                                  JAIScore,        
                                  LAIScore,        
                                  NoofJobs,        
          [Time],        
                                  IsActive,        
                                  CreatedBy,        
                                  CreatedDate,        
                                  TimeZone,        
                                  Hours,        
                                  Minutes,        
                                  Meridiem,        
                                  [SourceID]        
                                 )        
                                 VALUES        
                                 (LTRIM(RTRIM(@value)),        
                                  @JobScrapingCompanyID,        
                                  @JAIScore,        
                                  @LAIScore,        
                                  @NoofJobs,        
                                  DBO.udf_SC_GetDateTimeToEST(@Hour, @Minute, @Meridian, @Timezone),        
                                  1,        
                                  @UserID,        
                                  GETDATE(),        
                                  @Timezone,        
                                  @Hour,        
                                  @Minute,        
                                  @Meridian,        
                                  @Src        
                                 );        
                                 SET @ID = IDENT_CURRENT('SubscribeScore');        
                             END;        
                         ELSE        
                         IF @value <> ''        
                            AND EXISTS        
                         (        
                             SELECT 1        
                             FROM SubscribeScore WITH (NOLOCK)        
                             WHERE JobScrapingCompanyID = @JobScrapingCompanyID        
                                   AND EmailTo = @value        
                                   AND IsActive = 1        
                         )        
                             BEGIN        
                                 UPDATE SubscribeScore        
                                   SET        
                                       JAIScore = @JAIScore,        
                                       LAIScore = @LAIScore,        
                                       NoofJobs = @NoofJobs,        
                                       [Time] = DBO.udf_SC_GetDateTimeToEST(@Hour, @Minute, @Meridian, @Timezone),        
                                       ModifiedBy = @UserID,        
                                       ModifiedDate = GETDATE(),        
                                       TimeZone = @TimeZone,        
                                       Hours = @Hour,        
                                       Minutes = @Minute,        
                                       Meridiem = @Meridian,        
          [SourceID] = @Src        
                                 WHERE EmailTo = @value        
                                       AND JobScrapingCompanyID = @JobScrapingCompanyID;        
                                 SET @ID = @SubscribeScoreId;        
                             END;        
                         IF @IsInstantEmail > 0        
                             BEGIN        
                                 EXEC USP_SC_Job_SendEmailToSubscribeUser        
                                      @ID,        
                                      @IsInstantEmail;        
                             END;        
    
                    -- write your logic here        
                         SET @pos = CHARINDEX(',', @EmailTo, @pos+@len)+1;        
                     END;        
             END;        
             SELECT 1;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
             SELECT 0;        
         END CATCH;        
         SET NOCOUNT OFF;        
     END;

GO

