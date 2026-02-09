
CREATE PROCEDURE[Usp_SC_IUD_SubscibeScore]
-- ==========================================================================================
-- Author:		Vishakha Thorave
-- Create date:	10 Jan 2020
-- Description:	Insert/Update subscribe score entries 
-- EXEC command:EXEC Usp_SC_IUD_SubscibeScore 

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
                 --SET @EmailTo = @EmailTo+',';
                 SET @Time = CONVERT(VARCHAR, GETDATE());
					 print @SubscribeScoreId 
                 IF @IsActive = 0
                    AND @SubscribeScoreId <> 0
                    AND @EmailTo IS NULL
					
                     BEGIN
					 BEGIN TRANSACTION;
                         UPDATE SubscribeScore
                           SET
                               IsActive = 0,
                              -- ModifiedBy = @UserID,
                               ModifiedDate = GETDATE()
                         WHERE SubscribeScoreID = @SubscribeScoreId;
						 select @@ROWCOUNT
					 COMMIT TRANSACTION;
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
						select @@ROWCOUNT
                     END;
			     DECLARE @Src INT = 0
				 IF  @EmailTo IS NOT NULL
				    BEGIN	
                      IF @SubscribeScoreId = 0			   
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
                                 (LTRIM(RTRIM(@EmailTo)),
                                  @JobScrapingCompanyID,
                                  @JAIScore,
                                  @LAIScore,
                                  @NoofJobs,
                                  DBO.Udf_SC_GetDateTimeToEST(@Hour, @Minute, @Meridian, @Timezone),
                                  @IsActive,
                                  @UserID,
                                  GETDATE(),
                                  @Timezone,
                                  @Hour,
                                  @Minute,
                                  @Meridian,
                                  @Src
                                 );
                            SELECT IDENT_CURRENT('SubscribeScore');															
                       END;
                 ELSE
                     BEGIN	
                      UPDATE SubscribeScore
                                   SET
                                       JAIScore = @JAIScore,
                                       LAIScore = @LAIScore,
									   EmailTo =@EmailTo,
                                       NoofJobs = @NoofJobs,
									   IsActive =@IsActive,
                                       [Time] = DBO.Udf_SC_GetDateTimeToEST(@Hour, @Minute, @Meridian, @Timezone),
                                       ModifiedBy = @UserID,
                                       ModifiedDate = GETDATE(),
                                       TimeZone = @TimeZone,
                                       Hours = @Hour,
                                       Minutes = @Minute,
                                       Meridiem = @Meridian,
										[SourceID] = @Src
                                 WHERE
                                       SubscribeScoreId = @SubscribeScoreId;
                           select @SubscribeScoreId;								
                        END;
                    END;                             
             END;       
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

