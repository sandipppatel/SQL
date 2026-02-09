CREATE PROCEDURE [Beta_usp_Insert_ContractDocumentClearance_Notification_ToUser] 
      
/*      
Author  : SHAILESH DESAI      
Created On : 12/May/2021      
Description : Selection for offer accpeted  Notification Details...............      
Parameters : EXEC  [dbo].[Beta_usp_Insert_ContractDocumentClearance_Notification_ToUser] 10949072,1081,2,1              
*/      
      
/*      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.	UpdatedDate   UpdatedBy			Description      
1		03 AUG 2023   Shailesh Desai	Changes in Concate AM and SDM email With TL Email (Failed to Concat)      
2		22 Apr 2025	  Vaibhavi Raval	Replace SP-ATS URL -> TA-ATS URL      
*/      
@SelectionID         INT     = 0,      
@UserID              INT     = 0,      
@CompanyID           TINYINT = 0      
AS      
     BEGIN      
         BEGIN TRY      
             SET NOCOUNT ON;      
    DECLARE @ParentCompanyID INT=1  
    SELECT @ParentCompanyID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.ParentCompany'  
  
    IF OBJECT_ID('tempdb..#Temp_ContractDoc')IS NOT NULL      
    BEGIN      
    DROP TABLE #Temp_ContractDoc;      
    END      
             IF OBJECT_ID('tempdb..#Temp_MapDoc')IS NOT NULL      
    BEGIN      
    DROP TABLE #Temp_MapDoc;      
    END      
    IF OBJECT_ID('tempdb..#EmailToNotificationAttachment')IS NOT NULL      
    BEGIN      
    DROP TABLE #EmailToNotificationAttachment;      
    END      
      
          
      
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
			 DECLARE @TLEmail VARCHAR(50)= NULL;      
      
             DECLARE @RequirementCode VARCHAR(50)= NULL;      
             DECLARE @RequirementID INT= 0;      
             DECLARE @CandidateID INT= 0;      
             DECLARE @url VARCHAR(1000)= NULL;      
			 DECLARE @Curl VARCHAR(1000)= NULL;      
			 DECLARE @RequirementLoc VARCHAR(1000)= NULL;      
			 DECLARE @JobTitle VARCHAR(1000)= NULL      
			 DECLARE @Comment VARCHAR(1000)= NULL      
			 DECLARE @OnBoardConversationDate VARCHAR(100) = NULL      
			 DECLARE @Subject VARCHAR(200)= NULL;      
			 DECLARE @ClientID INT= 0;      
			 DECLARE @EmploymentOATXNID INT= 0;      
			 DECLARE @SourceProsUrl VARCHAR(500) = NULL;
          
      
			 DECLARE @html nvarchar(max)='', @table nvarchar(max)='',@row varchar(max);          
			 DECLARE @min INT,@Max INT      
                   
			SELECT @EmailBody = ViewContent      
			  ,@Subject=ViewName      
			  FROM ViewMaster WITH (NOLOCK)      
              WHERE ViewPath = '/Views/MailTemplate/InternalEmploymentDocumentClearanceNotification.cshtml'      
                           AND CompanyID = @CompanyID;   
						  
   --SELECT @url=KeyValue      
   --                  FROM AppConfig WITH (NOLOCK)      
   --                  WHERE KeyText = 'SiteURL'      
   --                        AND CompanyID = @ParentCompanyID;
   
   SELECT @SourceProsUrl = KeyValue    
				 FROM AppConfig    
				WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL';
                  
      SELECT @CandidateID = s.CandidateID,      
			 @CandidateName = ISNULL(NULLIF(CONCAT(CC.FirstName, ' ', NULLIF(CONCAT(CC.LastName, ' '), ' ')), ''), CC.Email),      
                            @ClientName = ISNULL(CM.ClientName, ''),      
                            @RequirementCode = ISNULL(RM.RequirementCode, ''),      
                            @RequirementID = RM.RequirementID,                                  
                            @AMName = ISNULL(ACname.DisplayUserName, ''),      
			 @AMEmail= ISNULL(ACname.UserEmail, ''),      
			 @SDMEmail=ISNULL(SDM.UserEmail, ''),      
			 @TLEmail=ISNULL(TL.UserEmail, ''),      
			                      @ClientID = CM.ClientID,      
			 @RequirementLoc = AD.Address1 +' '+ AD.CityName +' '+ AD.StateShortName + ' '+ AD.ZIPCode      
			 ,@JobTitle = JTM.JobTitleText      
			 ,@EmploymentOATXNID = EOATXN.EmploymentOATXNID      
			 ,@Comment = OAM.Comment      
			 ,@OnBoardConversationDate = ISNULL(CONVERT(VARCHAR(12),OBST.CreatedDate,101),NULL)      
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
        LEFT OUTER JOIN UserMaster TL WITH (NOLOCK) ON TL.UserID = RUT.TeamLead      
                          LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID      
                          LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID      
        LEFT JOIN OnBoardingStatusTxn OBST WITH(NOLOCK) ON OBST.OfferAcceptedID = OAM.OfferAcceptedID AND OBST.OnBoardingStatusID = 1      
                     WHERE s.SelectionID = @SelectionID      
                           AND MS.ActionTaken = 7      
                           AND SS.ActionID = 7                                 AND ss.CompanyID = @CompanyID;      
      
              
        SET @EmailBody = REPLACE(@EmailBody, '#CandidateURL#', @Curl);      
        SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', @CandidateName);      
                             SET @EmailBody = REPLACE(@EmailBody, '#ClientName#', @ClientName);      
        SET @EmailBody = REPLACE(@EmailBody, '#AMName#', @AMName);      
		SET @EmailBody = REPLACE(@EmailBody, '#JobTitle#', @JobTitle);      
                             SET @EmailBody = REPLACE(@EmailBody, '#WorkLocation#', ISNULL(@RequirementLoc,'--'));      
        SET @EmailBody = REPLACE(@EmailBody, '#Comments#', ISNULL(@Comment,'--'));      
        SET @EmailBody = REPLACE(@EmailBody, '#OnBoardConversationDate#', ISNULL(CONVERT(VARCHAR(12),@OnBoardConversationDate,101) ,'--'))      
        SET @EmailBody = REPLACE(@EmailBody, '#BICClearanceDate#', ISNULL(CONVERT(VARCHAR(12),@OnBoardConversationDate,101) ,'--'))      
      
      
       SELECT       
       ROW_NUMBER() OVER(ORDER BY CDOC.DocumentID DESC ) AS RowID      
       ,CDOC.DocumentID      
       ,DM.DocumentName      
       ,CDOC.ClientDocumentOnContractID      
       INTO #Temp_ContractDoc      
       FROM ClientContractTypeDocument CCTD WITH(NOLOCK)      
       Inner Join ClientDocumentOnContract CDOC WITH(NOLOCK) ON CDOC.ClientContractTypeDocumentID = CCTD.ClientContractTypeDocumentID      
       Inner Join DocumentMaster DM WITH(NOLOCK) ON DM.DocumentID = CDOC.DocumentID      
       WHERE CCTD.ClientID = @ClientID AND CDOC.IsClearance = 1      
      
       SELECT *       
       INTO #Temp_MapDoc      
       FROM ClientHiringDocument       
       WHERE ClientDocumentOnContractID IN(SELECT ClientDocumentOnContractID FROM #Temp_ContractDoc) AND EmploymentOATXNID = @EmploymentOATXNID      
        
         
      SELECT @min = MIN(RowID), @max = MAX(RowID)      
      FROM #Temp_ContractDoc      
            
        
      WHILE (@min <= @max)      
       BEGIN      
        SELECT @table = @table + '<tr style="border:none;"><td style="width: 180px; font-size: 12px; background-color: #c5c6c6; padding-left: 8px; text-align: right; font-weight: normal; border: 1px solid #dfdfdf;">'      
                +DocumentName      
                +N'</td>'      
                +N'<td style="width: 580px; font-size: 12px; padding: 8px; text-align: left; border: 1px solid #dfdfdf;">'                      
                +(CASE WHEN (SELECT 1 FROM #Temp_MapDoc WHERE ClientDocumentOnContractID IN(SELECT ClientDocumentOnContractID FROM #Temp_ContractDoc WHERE RowID=@min)) > 0 THEN 'Attached' ELSE 'Pending' END)      
                +N'</td>'      
                +N'</tr>'      
         FROM #Temp_ContractDoc WHERE RowID=@min      
        SET @min = @min + 1      
       END      
            
        
      SELECT @EMailBody=REPLACE(@EMailBody,'#TableString#',ISNULL(@table,''))      
      SELECT @EMailBody=REPLACE(@EMailBody,'#UserName#',@CurrentUserName)      
      SELECT @EMailBody=REPLACE(@EMailBody,'#ExtNo#',@Ext)      
      SELECT @EMailBody=REPLACE(@EMailBody,'#UserEmail#',@CurrentUserEmail)      
      
      
                     IF(@EmailBody IS NOT NULL)      
                         BEGIN      
                             DECLARE @reqCode VARCHAR(50);      
                             DECLARE @EmailText VARCHAR(MAX);      
                             SET @EmailText = @EmailBody;      
                             DECLARE @FinaleURL VARCHAR(500);                                  
              
                             DECLARE @EmailTo VARCHAR(500)= NULL;                                   
                                   
        IF(LEN(@AMEmail)>0)      
        BEGIN      
         IF(LEN(@SDMEmail)>0)      
          BEGIN      
           SET @EmailTo=@AMEmail+';'+@SDMEmail      
          END      
         ELSE      
          BEGIN      
           SET @EmailTo=@AMEmail      
          END      
      
          IF(LEN(@TLEmail)>0)      
     BEGIN      
            SET @EmailTo= @EmailTo + ';'+@TLEmail      
           END                
        END      
       ELSE      
        BEGIN      
         IF(LEN(@SDMEmail)>0)      
          BEGIN      
           SET @EmailTo=@SDMEmail      
          END      
      
          IF(LEN(@TLEmail)>0)      
           BEGIN      
            SET @EmailTo= @EmailTo + ';'+@TLEmail      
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
              
          SELECT @ID AS EmailNotificationToUserID      
            ,HiringDocumentName      
            ,HiringDocument      
            ,DocumentExtension      
            ,DocumentType      
            ,CompanyID      
            ,ROW_NUMBER() OVER(ORDER BY ClientHiringDocumentID DESC ) AS RowID       
            INTO #EmailToNotificationAttachment                
           FROM ClientHiringDocument       
           WHERE ClientDocumentOnContractID IN(SELECT ClientDocumentOnContractID FROM #Temp_ContractDoc)       
           AND EmploymentOATXNID = @EmploymentOATXNID             
                 
      SELECT @min = MIN(RowID), @max = MAX(RowID)      
      FROM #EmailToNotificationAttachment            
        
      WHILE (@min <= @max)      
       BEGIN      
        DECLARE @EmailNotificationToUserID  INT     = 0,      
          @AttachmentName      VARCHAR(300)   = NULL,      
          @AttachedDocument    VARBINARY(MAX) = NULL,      
          @DocumentExtension VARCHAR(10)    = NULL,      
          @DocumentType      VARCHAR(100)   = NULL,      
          @CompanysID           INT            = 1      
      
        SELECT @EmailNotificationToUserID = EmailNotificationToUserID      
         ,@AttachmentName = HiringDocumentName      
         ,@AttachedDocument = HiringDocument      
         ,@DocumentExtension = DocumentExtension      
         ,@DocumentType = DocumentType      
         ,@CompanysID = CompanyID               
        FROM #EmailToNotificationAttachment WHERE RowID = @min      
      
        EXEC Beta_usp_IU_EmailToNotificationAttachment              
        @EmailNotificationToUserID,@AttachmentName,@AttachedDocument,@DocumentExtension,@DocumentType,@CompanysID      
      
        SET @min = @min + 1      
       END;      
                     
                         END;      
                       
             SET NOCOUNT OFF;      
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
         END CATCH;      
     END;

GO

