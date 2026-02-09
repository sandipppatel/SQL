  
CREATE PROCEDURE [Beta_Usp_Email_Reminder_CCTTrainingInvoice]  
-- =============================================  
-- Author:  Sweta Rana  
-- Create date: 25-8-2020  
-- Description: Send email Account Team,AccountManger,Recruiter  
---    EXEC [Beta_Usp_Email_Reminder_CCTTrainingInvoice]  
  
--Update : Sweta Rana   
--Date : 4-2-2021  
--Update OfferAccepted IsCCTTrainingReminderMailSent flag when Email is sent to User  
-- Change in where condition for Email sent  
-- =============================================  
  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
         DECLARE @FromEmailID VARCHAR(1000)= '';  
         DECLARE @UserID INT= 0;  
     DECLARE @SiteURL varchar(2000)  
     DECLARE @OldSourceProsURL varchar(1000)=''  
       
         -- commented query select wrong selection of fromID   
         --SELECT @FromEmailID = FM.FromEmailID,  
         --       @UserID = UM.UserID  
         --FROM UserMaster UM WITH (NOLOCK)  
         --     INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON FM.UserID = UM.UserID  
         --                                                   AND FM.IsActive = 1  
         --                                                    AND FM.ClientAccountTypeID = 1  
         --WHERE FM.UserID = 55  
         --      AND UM.CompanyID = 1;  
  
  SELECT @FromEmailID = FM.FromEmailID,  
               @UserID = UM.UserID  
         FROM UserMaster UM WITH (NOLOCK)  
              INNER JOIN usercompanytxn UCT WITH(NOLOCK)  
    ON UM.UserID=Uct.UserID  
     INNER JOIN FromEmailMaster FM WITH (NOLOCK)   
    ON FM.fromEmailID=UCT.FromEmailID  
                                                              
         WHERE UM.UserID = 55  
               AND UCT.IsActive = 1  
   AND UCT.ClientAccountTypeID = 1  
      
      
    SET @SiteURL=(SELECT KeyValue from AppConfig WITH (NOLOCK) where CompanyID=1 and KeyText='TalentArbor.SiteURL')  
    SET @OldSourceProsURL=(SELECT KeyValue from AppConfig WITH (NOLOCK) where CompanyID=1 and KeyText='SiteURL.Old')  
       
  
         -- Insert statements for procedure here  
         BEGIN TRY  
             IF OBJECT_ID('tmpdb..#TempCandlistToStart') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #TempCandlistToStart;  
                 END;  
             WITH CTE  
                  AS (SELECT DISTINCT  
                             CandidateID = CM.CandidateID,  
                             CandidateName = ISNULL(Cm.CandidateName,''),  
                             AMEmail = ACname.UserEmail,  
                             TLEmail = TeamLead.UserEmail,  
                             ClientName = ISNULL(Client.ClientName, ''),  
                             RequirementCode = ISNULL(RM.RequirementCode, ''),  
                             RequirementID = RM.RequirementID,  
                             ClientID = Client.ClientID,  
                             StartDate = E.EmploymentStartDate,  
        OfferAcceptedID=OAM.OfferAcceptedID,  
                             ROW_NUMBER() OVER(ORDER BY cm.candidateID) AS rowid  
                      FROM Employment E WITH (NOLOCK)  
                           LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
                           LEFT JOIN OfferAcceptedTXN OATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID  
                           LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OATXN.OfferAcceptedID = OAM.OfferAcceptedID  
                           LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON OATXN.MultipleSelectionID = MS.MultipleSelectionID  
                           LEFT JOIN Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
                           INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID  
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                           LEFT OUTER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rm.RequirementID = rut.RequirementID  
                           LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager  
                           LEFT OUTER JOIN UserMaster TeamLead WITH (NOLOCK) ON RUT.TeamLead = TeamLead.UserID  
                           INNER JOIN ClientMaster Client WITH (NOLOCK) ON RM.ClientID = Client.ClientID  
                      WHERE E.CompanyID = 1  
                            AND OAM.IsCCTTraining = 1  
                            AND CAST(E.EmploymentStartDate AS DATE) <= CAST(GETDATE() AS DATE)-- Sweta Rana - 4-2-2021  
       AND (OAM.IsCCTTrainingReminderMailSent IS NULL OR OAM.IsCCTTrainingReminderMailSent=0)) -- Sweta Rana - 4-2-2021  
      
  
                  --SELECT DATA FROM CTE  
                  SELECT rowid,  
                         CandidateID,  
                         CandidateName,  
                         AMEmail,  
                         TLEmail,  
                         ClientID,  
                         ClientName,  
                         RequirementID,  
                         RequirementCode,  
                         StartDate,  
       OfferAcceptedID  
                  INTO #TempCandlistToStart  
                  FROM CTE;  
             DECLARE @min INT= 1, @max INT= 0;  
             SELECT @min = 1,  
                    @max = COUNT(rowid)  
             FROM #TempCandlistToStart;  
  
       
             WHILE(@max >= @min)  
                 BEGIN  
                     DECLARE @CandidateID INT= 0;  
                     DECLARE @CandidateName VARCHAR(200)= '';  
                     DECLARE @ClientName VARCHAR(200)= '';  
                     DECLARE @ClientID INT= 0;  
                     DECLARE @RequirementCode VARCHAR(200)= '';  
                     DECLARE @RequirementID INT= 0;  
                     DECLARE @EmailBody VARCHAR(MAX)= '';  
                     DECLARE @EmailTo VARCHAR(1000)= '';  
                     DECLARE @EmailCC VARCHAR(1000)= '';  
                     DECLARE @EmailBCC VARCHAR(1000)= '';  
                     DECLARE @EmailSubject VARCHAR(1000)= '';  
      DECLARE @OfferAcceptedID INT=0  
                     SET @EmailBody =  
                     (  
                         SELECT ViewContent  
                         FROM ViewMaster WITH (NOLOCK)  
                         WHERE ViewPath = '/Views/MailTemplate/InternalCCTTrainingCompletionEmail.cshtml'  
                               AND CompanyID = 1  
                     );  
                     SELECT @CandidateID = CandidateID,  
                            @CandidateName = CandidateName,  
                            @RequirementID = RequirementID,  
                            @RequirementCode = RequirementCode,  
                            @ClientName = ClientName,  
       @ClientID = ClientID,  
                            @EmailSubject = 'CCT Training Invoice : Reminder '+' '+ISNULL(@CandidateName,''),  
                            @EmailTo = (SELECT KeyValue from AppConfig WITH (NOLOCK) where CompanyID=1 and KeyText='CCTTraining.InvoiceReminderMail.To'),  
                            @EmailCC = AMEmail+';'+TLEmail+';'+'hr@rangam.com'+';'+'PrakashChavada@rangam.com',  
        @EmailBCC='error.sourcepros@rangam.com',  
        @OfferAcceptedID=OfferAcceptedID  
                     FROM #TempCandlistToStart  
                     WHERE rowId = @max;  
                     DECLARE @EmailText VARCHAR(MAX)= NULL;  
  
      IF(@ClientID=191) -- add Abbvie email   
      BEGIN  
      IF(@EmailCC <> '')  
       BEGIN  
        SET @EmailCC=@EmailCC+';'+'Abbvie@rangam.com'  
       END  
      ELSE  
       BEGIN  
        SET @EmailCC='Abbvie@rangam.com'  
       END  
      END  
        
                     IF(@EmailBody <> '')  
                         BEGIN  
                             SET @EmailText = @EmailBody;  
                             SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));  
                             SET @EmailText = REPLACE(@EmailText, '#JobCode#', ISNULL(@RequirementCode, ''));  
                             SET @EmailText = REPLACE(@EmailText, '#ClientName#', ISNULL(@ClientName, ''));  
         SET @EmailText = REPLACE(@EmailText, '#CandidateURL#', @SiteURL+'TalentManagement/Candidate/Details/'+ ltrim(rtrim(str(@CandidateID))));  
         SET @EmailText = REPLACE(@EmailText, '#RequirementURL#', @SiteURL+'TalentManagement/Requirement/Details/'+ ltrim(rtrim(str(@RequirementID))));  
         SET @EmailText = REPLACE(@EmailText, '#SPFinanceURL#', @OldSourceProsURL+'/Finance/TimeSheet/TimeSheetHome')  
           
                         END;  
                     DECLARE @ID INT= 0;  
     select @CandidateID  
     IF(@ClientID=191) -- send email only for Abbvie client  
     BEGIN  
                     EXEC Beta_usp_IU_EmailNotificationToUser  
                                   @EmailTo,  
                                   @EmailBCC,  
                                   @EmailCC,  
                                   @EmailSubject,  
                                   @EmailText,  
                                   @FromEmailID,  
                                   @UserID,  
                                   1,  
                                   @ID OUTPUT;  
     END  
  
  
           IF(@ID > 0) -- Sweta Rana - 4-2-2021  
           BEGIN  
         Update OfferAcceptedMaster Set IsCCTTrainingReminderMailSent=1 WHERE OfferAcceptedID=@OfferAcceptedID  
           END  
                              SELECT @ID;  
  
  
       SET @max = @max - 1    
                 END;  
             DROP TABLE #TempCandlistToStart;  
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 ROLLBACK TRAN;  
             EXEC uspErrorHandling;  
             SELECT 0 AS 'Result';  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

