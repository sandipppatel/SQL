CREATE PROCEDURE [Beta_usp_Insert_ContactClientITForHardware_Notification_ToUser] 
    
/*    
Author  : HARESH KYADA    
Created On : 01/02/2019    
Description : Selection for offer accpeted  Notification Details...............    
Parameters : EXEC  [dbo].[Beta_usp_Insert_ContactClientITForHardware_Notification_ToUser] 10949072,1081,2,1
-- =============================================  
-- Change History   
-- No		Date			Author				Desc  
-- 1		22 Apr 2025		Vaibhavi Raval		Replace SP-ATS URL -> TA-ATS URL
-- ============================================= 
*/    
    
@SelectionID         INT     = 0,    
@UserID              INT     = 0,    
@ClientAccountTypeID INT     = 0,    
@CompanyID           TINYINT = 0    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
  
    DECLARE @ParentCompanyID INT=1  
    SELECT @ParentCompanyID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.ParentCompany'  
  
             DECLARE @EmailBody VARCHAR(MAX)= NULL;    
             DECLARE @FromEmailID INT= 0;    
             DECLARE @Ext VARCHAR(5)= NULL;    
             DECLARE @CurrentUserEmail VARCHAR(255)= NULL;    
             DECLARE @CurrentUserName VARCHAR(50)= '';    
             DECLARE @LoginUserEmail VARCHAR(50)= '';    
             SELECT @Ext = ISNULL(Extension, ''),    
                    @FromEmailID = FM.FromEmailID,    
                    @CurrentUserEmail = UM.UserEmail,    
                    @CurrentUserName = UM.DisplayUserName,    
                    @LoginUserEmail = um.UserEmail    
             FROM UserMaster UM WITH (NOLOCK)    
                  INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = um.UserID    
                  INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON uct.FromEmailID = FM.FromEmailID    
                                                                 AND FM.IsActive = 1    
             WHERE UM.UserID = 55    
                   AND uct.ClientAccountTypeID = 1    
                   AND UCT.CompanyID = @CompanyID;    
    
             DECLARE @CandidateName VARCHAR(150)= NULL;    
             DECLARE @CandidateEmail VARCHAR(255)= NULL;    
             DECLARE @HomePhone VARCHAR(20)= NULL;    
             DECLARE @WorkPhone VARCHAR(20)= NULL;    
             DECLARE @MobilePhone VARCHAR(20)= NULL;    
             DECLARE @ClientName VARCHAR(200)= NULL;    
             DECLARE @AMName VARCHAR(50)= NULL;    
    DECLARE @AMEmail VARCHAR(50)= NULL;    
    DECLARE @SDMEmail VARCHAR(50)= NULL;    
    
             DECLARE @RequirementCode VARCHAR(50)= NULL;    
             DECLARE @RequirementID INT= 0;    
             DECLARE @CandidateID INT= 0;    
             DECLARE @url VARCHAR(1000)= NULL;    
    DECLARE @Curl VARCHAR(1000)= NULL, @SourceProsUrl VARCHAR(500) = NULL;    
    
             DECLARE @Subject VARCHAR(200)= NULL;    
             DECLARE @ClientID INT= 0;    
                 
    SELECT @EmailBody = ViewContent    
      ,@Subject=ViewName    
                     FROM ViewMaster WITH (NOLOCK)    
                     WHERE ViewPath = '/Views/MailTemplate/ContactClientITforLaptop.cshtml'    
                           AND CompanyID = @CompanyID;    
                 
   --SELECT @url=KeyValue    
   --                  FROM AppConfig WITH (NOLOCK)    
   --                  WHERE KeyText = 'SiteURL'    
   --                        AND CompanyID = @ParentCompanyID;
   
   SELECT @SourceProsUrl = KeyValue    
				 FROM AppConfig    
				WHERE CompanyID = @ParentCompanyID AND KeyText = 'TalentArbor.SiteURL';
                
      SELECT @CandidateID = s.CandidateID,    
                            @CandidateName = ISNULL(NULLIF(CONCAT(CC.FirstName, ' ', NULLIF(CONCAT(CC.LastName, ' '), ' ')), ''), CC.Email),    
                            @ClientName = ISNULL(CM.ClientName, ''),    
                            @RequirementCode = ISNULL(RM.RequirementCode, ''),    
                            @RequirementID = RM.RequirementID,                                
                            @AMName = ISNULL(ACname.DisplayUserName, ''),    
       @AMEmail= ISNULL(ACname.UserEmail, ''),    
       @SDMEmail=ISNULL(SDM.UserEmail, ''),    
                            @ClientID = CM.ClientID,    
       @url=@SourceProsUrl+'TalentManagement/HumanResource/HardwareRequest?selid='+LTRIM(RTRIM(STR(S.SelectionID)))    
       ,@Curl=@SourceProsUrl+'TalentManagement/Candidate/Details/'+LTRIM(RTRIM(STR(S.CandidateID)))    
     FROM Selection s WITH (NOLOCK)    
                          INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                          INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = s.SelectionID    
                          INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                          INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAm.OfferAcceptedID = OAT.OfferAcceptedID    
                          INNER JOIN PayRateTypeMaster PTM WITH (NOLOCK) ON PTM.PayRateTypeID = OAM.PayRateTypeID    
                          LEFT OUTER JOIN OfferAcceptedPerDiem OAPD WITH (NOLOCK) ON OAPD.OfferAcceptedID = OAM.OfferAcceptedID    
                          INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
                          INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                          INNER JOIN CandidateMaster CC WITH (NOLOCK) ON CC.CandidateID = S.CandidateID    
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
                          INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                          INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
                          INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
                          LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager    
						  LEFT OUTER JOIN UserMaster SDM WITH (NOLOCK) ON SDM.UserID = RUT.SDMID    
                          LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID    
                          LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID    
                     WHERE s.SelectionID = @SelectionID    
                           AND MS.ActionTaken = 7    
                           AND SS.ActionID = 7    
                           AND ss.CompanyID = @CompanyID;    
                     IF(@EmailBody IS NOT NULL)    
                         BEGIN    
                             DECLARE @reqCode VARCHAR(50);    
                             DECLARE @EmailText VARCHAR(MAX);    
                             SET @EmailText = @EmailBody;    
                             DECLARE @FinaleURL VARCHAR(500);    
                                 
                             SET @EmailText = REPLACE(@EmailText, '#CandidateName#', @CandidateName);    
                             SET @EmailText = REPLACE(@EmailText, '#RequestForm#', @url);    
							 SET @EmailText = REPLACE(@EmailText, '#CandidateLink#', @curl);    
                              
                             DECLARE @EmailTo VARCHAR(500)= NULL;    
                             SELECT @EmailTo = keyValue    
                             FROM AppConfig(NOLOCK)    
                             WHERE KeyText = 'RCI.Common.HR'    
                                   AND CompanyID = @ParentCompanyID;    
                                 
        IF(LEN(@AMEmail)>0)    
        BEGIN    
         IF(LEN(@SDMEmail)>0)    
          BEGIN    
           SET @EmailTo=@AMEmail+';'+@SDMEmail+';'+@EmailTo    
          END    
         ELSE    
          BEGIN    
           SET @EmailTo=@AMEmail+';'+@EmailTo    
          END    
        END    
       ELSE    
        BEGIN    
         IF(LEN(@SDMEmail)>0)    
          BEGIN    
           SET @EmailTo=@SDMEmail+';'+@EmailTo    
          END    
        END    
    
    
    
        DECLARE @ID INT= 0;    
                             SET @FromEmailID = ISNULL(@FromEmailID, 1);    
                             EXEC Beta_usp_IU_EmailNotificationToUser    
                                  @EmailTo,    
                                  '',    
								  NULL,    
                                  @Subject,    
                                  @EmailText,    
                                  @FromEmailID,    
                                  @UserID,    
                                  @CompanyID,    
                                  @ID OUTPUT;    
                         END;    
                     
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

