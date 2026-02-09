
    
CREATE PROCEDURE [dbo].[Beta_Usp_Career_Email_JobAlert_NotificationToCandidate]    
-- =============================================    
-- Author  : SANDIP PATEL and APEKSHA PATEL    
-- Create date : 15-May-2020    
-- Description : Based of Set frequency in JobAlert Notification email send to candidate with Matching job list    
-- Parameters : Exec [Beta_Usp_Career_Email_JobAlert_NotificationToCandidate]     
--Update History    
-- =============================================    
--S.NO   Date    Name    Description    
--1    03-Apr-2025   Srishti Gaur  Replace Carrer URL to TA     
-- =============================================    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             IF OBJECT_ID('tempdb..#TempAlertList') IS NOT NULL    
                 BEGIN    
                     DROP TABLE #TempAlertList;    
                 END;    
     CREATE TABLE #TempAlertList(Srno INT IDENTITY(1,1), JobAlertMasterID int )        
    
     Insert into #TempAlertList(JobAlertMasterID )        
             SELECT Distinct JAM.JobAlertMasterID    
             FROM JobAlertMaster JAM WITH (NOLOCK) Inner join     
    JobAlertTxn JAT WITH(NOLOCK) ON JAM.JobAlertMasterID = JAT.JobAlertMasterID    
             WHERE --JobAlertMasterID IN(1, 3, 4);    
             ((Frequency = 'Daily')    
              OR (Frequency = 'Alternate day'    
     AND CAST(GETDATE() AS DATE) = CAST(SetAlternateDate AS DATE)))    
     AND IsAlertActive = 1    
     AND IsSent <> 1;    
    
    
             IF OBJECT_ID('tempdb..#JobAlertForAlternetdayList') IS NOT NULL    
                 BEGIN    
                     DROP TABLE #JobAlertForAlternetdayList;    
                 END;    
                 
     SELECT ROW_NUMBER() OVER(ORDER BY JAM.JobAlertMasterID) Srno,    
                    JAM.JobAlertMasterID    
             INTO #JobAlertForAlternetdayList    
             FROM JobAlertMaster JAM WITH (NOLOCK) Inner join     
    JobAlertTxn JAT WITH(NOLOCK) ON JAM.JobAlertMasterID = JAT.JobAlertMasterID    
             WHERE(Frequency = 'Alternate day'    
                    AND CAST(GETDATE() AS DATE) = CAST(SetAlternateDate AS DATE))    
     AND IsAlertActive = 1    
     AND IsSent <> 1;    
    
       
    
             Select * from #TempAlertList WITH(NOLOCK)    
             Select * from #JobAlertForAlternetdayList WITH(NOLOCK)    
    
    
             DECLARE @RangamCareerSiteUrl VARCHAR(500), @EmailSubject VARCHAR(1000)= '', @EmailBodyOrg NVARCHAR(MAX)= '';    
             SELECT @EmailSubject = TemplateTitle,    
                    @EmailBodyOrg = TemplateFile    
             FROM TemplateMaster WITH (NOLOCK)    
             WHERE TemplateID = 97;    
    
             SELECT @RangamCareerSiteUrl = KeyValue    
             FROM AppConfig WITH (NOLOCK)    
             WHERE CompanyID = 1    
                   AND KeyText = 'TalentArbor.SiteUrl';    
    
             DECLARE @min INT= 1, @Max INT= 0;    
             SELECT @max = MAX(SrNo) FROM #TempAlertList WITH (NOLOCK);    
    
             WHILE @min <= @max    
                 BEGIN    
                     IF OBJECT_ID('tempdb..#SQLQuery') IS NOT NULL    
                         BEGIN    
                             DROP TABLE #SQLQuery;    
                         END;    
                     IF OBJECT_ID('tempdb..#QRst') IS NOT NULL    
                         BEGIN    
                             DROP TABLE #QRst;    
                         END;    
                     DECLARE @ToEmail VARCHAR(250)= '', @JobAlertMasterID INT= 0, @RequirementListing VARCHAR(MAX)= '';    
                     SELECT JAM.Email,    
                            JAT.JobAlertMasterID,    
                            '<a target="_blank" href="'+@RangamCareerSiteUrl+'/job/details/'+LTRIM(STR(RM.RequirementID))+'"><b>'+JM.JobTitleText+'</b></a>' AS JobTitleText,    
                            'Job Duration: '+RM.RequirementDuration AS RequirementDuration,    
                            'Address: '+AD.BaseAddress AS Location,    
                            --'Posted Date: '+CONVERT( VARCHAR(10), RM.CreatedDate, 103) PostedDate,    
                            RM.CreatedDate,    
                            RM.RequirementID    
                     INTO #SQLQuery    
                     FROM JobAlertTxn JAT WITH (NOLOCK)    
                          INNER JOIN JobAlertMaster JAM WITH (NOLOCK) ON JAm.JobAlertMasterID = JAT.JobAlertMasterID    
                          INNER JOIN #TempAlertList Tmp WITH (NOLOCK) ON Tmp.JobAlertMasterID = JAT.JobAlertMasterID    
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = JAT.RequirementID    
                          INNER JOIN JobTitleMaster JM WITH (NOLOCK) ON RM.JobTitleID = JM.JobTitleID    
                          INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID    
                          INNER JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON RL.AddressID = AD.AddressID    
                     WHERE Srno = @min      
      AND IsSent <> 1    
                     ORDER BY RM.RequirementID DESC;    
    
                     SELECT @ToEmail = Email,    
                            @JobAlertMasterID = JobAlertMasterID    
                     FROM #SQLQuery;    
    
                     ------ Code for Generating the HTML table from Data Row     
                     DECLARE @SQLQuery NVARCHAR(4000)= NULL;    
                     SET @SQLQuery = 'Select JobTitleText, RequirementDuration, Location  from #SQLQuery ORDER BY RequirementID DESC';    
                     DECLARE @columnslist NVARCHAR(1000)= '';    
                     DECLARE @restOfQuery NVARCHAR(2000)= '';    
                     DECLARE @DynTSQL NVARCHAR(3000);    
                     DECLARE @FROMPOS INT;    
                     SET NOCOUNT ON;    
                     SELECT @columnslist+='ISNULL ('+NAME+','+''''+' '+''''+')'+','    
                     FROM sys.dm_exec_describe_first_result_set(@SQLQuery, NULL, 0);    
                     SET @columnslist = LEFT(@columnslist, LEN(@columnslist) - 1);    
                     SET @FROMPOS = CHARINDEX('FROM', @SQLQuery, 1);    
                     SET @restOfQuery = SUBSTRING(@SQLQuery, @FROMPOS, LEN(@SQLQuery)-@FROMPOS+1);    
                     SET @columnslist = REPLACE(@columnslist, '),', ') as TD,');    
                     SET @columnslist+=' as TD';    
                     SET @DynTSQL = CONCAT('Select STUFF((SELECT (SELECT ', @columnslist, ' ', @restOfQuery, ' FOR XML RAW (''TR''), ELEMENTS, TYPE) AS ''TBODY''', ' FOR XML PATH (''''), ROOT (''TABLE'')),1,1,'''')');    
                     CREATE TABLE #QRst(SS NVARCHAR(MAX));    
                     INSERT INTO #QRst    
                     EXEC (@DynTSQL);    
    
    
                     SELECT @RequirementListing = REPLACE(REPLACE(REPLACE(REPLACE(CONCAT('<', SS), '&lt;', '<'), '&gt;', '>'), '<TD>', '<P>'), '</TD>', '</P>')    
                     FROM #QRst;    
    
    
                     DECLARE @ID INT= 0, @EmailBody NVARCHAR(MAX)= '', @JobLocation VARCHAR(1000)= '', @JobKeyword VARCHAR(1000)= '', @NoofRequirement INT= 0, @Subject VARCHAR(1000)= '';    
    
                     SELECT @NoofRequirement = COUNT(1)    
                     FROM JobAlertTxn WITH (NOLOCK)    
                     WHERE JobAlertMasterID = @JobAlertMasterID;    
    
    
    
                     SELECT @JobKeyword = JA.Keywords,    
                            @JobLocation = (ISNULL(    
                                                  (    
                                                      SELECT STUFF(    
                                                                  (    
                                                                      SELECT ','+ZCM.ZIPCode+ISNULL(' ('+cities.CityName+',', '')+ISNULL(csm.StateShortName+',', '')+ISNULL(ZCM.ZIPCode+')', '')    
                                                                      FROM JobAlertLocationTxn crec WITH (NOLOCK)    
                                                                           LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON ZCM.ZIPCode = crec.ZIPCode    
                                                                           LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = ZCM.CityID    
                                                                           LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID    
                                                                      WHERE crec.JobAlertMasterID = JA.JobAlertMasterID    
                                                                      FOR XML PATH('')    
                                                                  ), 1, 1, '')    
                                                  )+'; ', '')+ISNULL(    
                                                                    (    
                                                                        SELECT STUFF(    
                                                                                    (    
                                                                                        SELECT ','+cities.CityName+ISNULL(' ('+cities.CityName+','+csm.StateShortName+')', '')    
                                                                                        FROM JobAlertLocationTxn crec WITH (NOLOCK)    
                                                                                             LEFT OUTER JOIN CityMaster cities WITH (NOLOCK) ON cities.CityID = crec.CityID    
                                                                                             LEFT OUTER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = cities.StateID    
                                                                                        WHERE crec.JobAlertMasterID = JA.JobAlertMasterID    
                                                                                        FOR XML PATH('')    
                                                                                    ), 1, 1, '')    
                                                                    )+'; ', '')+ISNULL(    
                                                                                      (    
                                                                                          SELECT STUFF(    
                                                                                                      (    
                                                                                                          SELECT ','+csm.StateName+ISNULL(' ('+csm.StateShortName+')', '')    
                                                                                                          FROM JobAlertLocationTxn crec WITH (NOLOCK)    
                                                                                                               INNER JOIN StateMaster csm WITH (NOLOCK) ON csm.StateID = crec.StateID    
                                                                                                          WHERE crec.JobAlertMasterID = JA.JobAlertMasterID    
                                                                                                                AND crec.CityID IS NULL    
                                                                                                          FOR XML PATH('')    
                                                                                                      ), 1, 1, '')    
                                                                                      )+'; ', ''))    
                     FROM JobAlertMaster JA WITH (nolock)    
                     WHERE JA.JobAlertMasterID = @JobAlertMasterID;    
                     --SELECT @Subject = REPLACE(REPLACE(@EmailSubject, '#Keywords#', ISNULL(@JobKeyword, '')), '#Location#', ISNULL(@JobLocation, ''));    
                     SELECT @Subject = @EmailSubject;    
                     SELECT @EmailBody = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@EmailBodyOrg, '#RequirementListing#', ISNULL(@RequirementListing, '')), '#NoOfJob#', LTRIM(STR(ISNULL(@NoofRequirement, 0)))), '#Keywords#', ISNULL(@JobKeyword, '')), '#Location#', ISNULL(@JobLocation, '')), '#JobAlertDeactivateURL#', @RangamCareerSiteUrl+'JobAlert/Delete/'+LTRIM(RTRIM(STR(@JobAlertMasterID)))), '#ManageJobURL#', @RangamCareerSiteUrl+'SupportProvider/JobAlert/IUAlert/'+LTRIM(RTRIM(STR(@JobAlertMasterID))));    
                         
                     ------- Select 'Insert into EmailToCandidate' , @EmailBody    
                     INSERT INTO [dbo].[EmailToCandidate]    
                     ([FromEmailID],    
                      [EmailTo],    
                      [EmailSubject],    
                      [EmailBody],    
                      [EmailSentDate],    
                      [EmailSentTypeID],    
                      [RequirementID],    
                      [UserID],    
                      CompanyID    
                     )    
                     VALUES    
                     (1,    
                      RTRIM(LTRIM(@ToEmail)),    
                      @Subject,    
                      RTRIM(LTRIM(@EmailBody)),    
                      GETDATE(),    
                      1,    
                      NULL,    
                      55,    
                      1    
                     );    
                     SET @ID = IDENT_CURRENT('EmailToCandidate');    
                     SET IDENTITY_INSERT Replica_EmailToCandidate ON;    
                     INSERT INTO [dbo].[Replica_EmailToCandidate]    
                     (EmailToCandidateID,    
                      [FromEmailID],    
                      [EmailTo],    
                      [EmailSubject],    
                      [EmailBody],    
                      [EmailSentDate],    
                      [EmailSentTypeID],    
                      [RequirementID],    
                      [UserID]    
                     )    
                            SELECT EmailToCandidateID,    
                                   FromEmailID,    
                                   EmailTo,    
                                   EmailSubject,    
                                   EmailBody,    
                                   EmailSentDate,    
                                   EmailSentTypeID,    
                                   RequirementID,    
                                   UserID    
                            FROM EmailToCandidate WITH (NOLOCK)    
                            WHERE EmailToCandidateID = @ID;    
                     SET IDENTITY_INSERT Replica_EmailToCandidate OFF;    
    
     ------ Add Code by Sandip Patel on 10Jun2020 for the App RTN Google cloud Notification.    
     INSERT INTO [dbo].RTNCloudNotification    
                                              (IsSend,    
                                               CandidateID,    
                                               RequirementID,    
                                               NotificationRequestDateTime,    
                                               NotificationID,    
           ActionID,    
           JobAlertMasterID    
                                              )    
                     SELECT 0,    
                            NULL,    
                            NULL,    
                            GETDATE(),    
                            17,    
        15,  --- > Action ID 15 Means Job alert list view     
        @JobAlertMasterID    
    
    
                     SET @min = @min + 1;    
                 END;    
    
             -----------  Update Alternet Day to table Field due to system easily get records.    
             UPDATE JobAlertMaster    
               SET    
                   SetAlternateDate = DATEADD(d, 2, GETDATE())    
             FROM #JobAlertForAlternetdayList T    
             WHERE T.JobAlertMasterID = JobAlertMaster.JobAlertMasterID;    
    
    UPDATE [JobAlertTxn] set IsSent = 1    
    FROM #TempAlertList t Where t.JobAlertMasterID = [JobAlertTxn].JobAlertMasterID    
    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
     END;

GO

