      
CREATE PROCEDURE  [dbo].[Usp_Service_ConsultantStartEmailSend_After306090DaysOfHire]       
/*      
 Author  : Shailesh Desai      
 Update date : 13-May-2024      
 Description : Get HIRED Candidate (includes only Hired status not any other status like terminated or project completed) list details.      
     Service will run Daily 8:00 AM EST          
  Parameters : Exec [Usp_Service_ConsultantStartEmailSend_After306090DaysOfHire]          
*/      
--Declare      
        
AS             
BEGIN                 
 BEGIN TRY         
  SET NOCOUNT ON        
        
  IF OBJECT_ID('tempdb..#tblCandidate')IS NOT NULL      
    BEGIN      
      DROP TABLE #tblCandidate      
    END      
  DECLARE @minCan INT      
        DECLARE @maxCan INT      
        DECLARE @CandidateID INT=0      
  DECLARE @SelectionID INT=0        
        Declare @Emailto varchar(255) = null      
  Declare @CandidateName varchar(255) = null      
  DECLARE @EmailSubjects varchar(1000) = null      
  DECLARE @ClientName varchar(250) = null      
  DECLARE @ClientHMEmail varchar(250) = null      
  DECLARE @EmploymentStartDate Date = null      
  DECLARE @UIDs table(ClientContactTxnID int)

  INSERT INTO @UIDs(ClientContactTxnID)
  Select [data] from DBO.Split((Select KeyValue From AppConfig WITH(NOLOCK) Where KeyText = 'Prevent_ConsultantStartEmailSend_After306090Days'),',')
      
  --Client email      
  DECLARE @ClientEmailSubjects varchar(1000) = null      
  

        
      
;WITH CTE AS(      
  SELECT       
   CC.CandidateID,      
   CC.Email,      
   ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,      
   CM.ClientName,      
   CAST(E.EmploymentStartDate AS DATE) EmploymentStartDate,      
   ISNULL(CHM.Email,CCT.Email) AS HMEmail,      
   S.SelectionID      
  FROM OfferAcceptedMaster OAM WITH(NOLOCK)       
   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)    ON OAM.OfferAcceptedID=OAT.OfferAcceptedID      
   INNER JOIN MultipleSelection MS WITH(NOLOCK)    ON MS.MultipleSelectionID=OAT.MultipleSelectionID      
   INNER JOIN Selection S WITH(NOLOCK)       ON S.SelectionID=MS.SelectionID      
   INNER JOIN RequirementMaster RM WITH(NOLOCK)    ON RM.RequirementID=S.RequirementID             
   LEFT JOIN RequirementHiringManagerTxn RHM WITH(NOLOCK)  ON RHM.RequirementID = RM.RequirementID      
   LEFT JOIN ClientHiringManagermaster CHM WITH(NOLOCK)  ON CHM.ClientHiringManagerID = RHM.ClientHiringManagerID      
   LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)   ON RVM.RequirementID = RM.RequirementID      
   LEFT JOIN ClientContactTxn CCT  WITH(NoLOCK)   ON CCT.ClientContactTxnID = RVM.ClientContactTxnID      
   INNER JOIN ClientMaster CM WITH(NOLOCK)      ON CM.ClientID=RM.ClientID                
   INNER JOIN CandidateMaster CC WITH(NOLOCK)     ON CC.CandidateID=S.CandidateID      
   left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CC.CandidateID      
   INNER JOIN SingleSelection SS WITH(NOLOCK)     ON SS.SelectionID=S.SelectionID         
   INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
   LEFT OUTER JOIN Employment E WITH (NOLOCK)     ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID         
   LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
   LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID             
   LEFT OUTER JOIN (      
     SELECT EmploymentOATXNID,EmploymentExpectedEndDate,      
     RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank      
     FROM EmploymentEnd           
     ) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1      
  WHERE (E.EmploymentStartDate = DATEADD(day, -30, CONVERT(date, GETDATE())) OR      
     E.EmploymentStartDate = DATEADD(day, -60, CONVERT(date, GETDATE())) OR      
     E.EmploymentStartDate = DATEADD(day, -90, CONVERT(date, GETDATE())))      
    AND OAM.HiringStatusID = 2       
    AND EPSM.EmploymentProjectStatusMasterID  IN (1,10,11)      
    AND SS.ActionID =  7               
    AND Ms.ActionTaken = 7      
    AND CM.ClientID <> 110      
    AND CM.ClientAccountTypeID = 1   
	AND NOT EXISTS(Select 1 from @UIDs t Where t.ClientContactTxnID =  CCT.ClientContactTxnID )---- not to send it to Dana Brown only.
-----	AND CM.ClientID <> 39 -------- not to send it to client JnJ.
  ORDER BY E.EmploymentStartDate OFFSET 0 ROWS)      
      
  SELECT *       
 ,ROW_NUMBER() over (order by CandidateID) as rowid       
  INTO #tblCandidate      
  FROM CTE      
      
  --SELECT * FROM #tblCandidate      
        
  SELECT @minCan = 1, @maxCan = COUNT(rowid)      
             FROM #tblCandidate      
             WHILE (@maxCan >= @minCan)      
                           BEGIN      
                                 SELECT @CandidateID = CandidateID      
         ,@Emailto = Email       
         ,@CandidateName = CandidateName       
         ,@ClientName = ClientName      
         ,@EmploymentStartDate = EmploymentStartDate      
         ,@ClientHMEmail = HMEmail      
         ,@SelectionID = SelectionID      
                                 FROM #tblCandidate      
                                 WHERE rowId = @maxCan      
      
         DECLARE @url VARCHAR(1000)=NULL      
         SELECT @url=KeyValue from AppConfig where KeyText='SiteURL' AND CompanyID=1      
         DECLARE @SiteUrl VARCHAR(500)=NULL      
         DECLARE @ActionName VARCHAR(50)='Survey/question?sp=';      
         DECLARE @SurveyMemberTypeID INT      
         DECLARE @SurveyMasterID INT       
         DECLARE @SiteUrlClient VARCHAR(500)=NULL        
               
         DECLARE @ClientSurveyMemberTypeID INT      
         DECLARE @ClientSurveyMasterID INT      
        
         SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='SiteURL.CRA.Rangam'      
         SELECT @SiteUrlClient=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='SiteURL.CRA.Rangam'      
      
         DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL      
         DECLARE @clientqs VARCHAR(500)=NULL,@clientencoded VARCHAR(500)=NULL       
               
         SET @qs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))       
         SET @clientqs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))       
      
         DECLARE @EmailBodyCandidate VARCHAR(MAX)= NULL;      
         DECLARE @EmailBodyClient VARCHAR(MAX)= NULL;      
      
         IF DATEDIFF(day, @EmploymentStartDate, GETDATE()) <= 30      
         BEGIN      
          SELECT @EmailBodyCandidate=ViewContent,@EmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/CelebratingYourFirstMonthMilestone.cshtml' AND CompanyID = 1      
          SELECT @EmailBodyClient=ViewContent,@ClientEmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/Celebrating30DaysofCollaborationwithConsultantName.cshtml' AND CompanyID = 1      
                          
          SELECT @SurveyMasterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.30daysAfterConsultantHire' AND CompanyID = 1                    
          SELECT @SurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WHERE SurveyMemberTypeName = 'Candidate'      
      
          SET @qs= @qs + '&smID='+ LTRIM(RTRIM(STR(@SurveyMasterID)))      
          SET @qs= @qs + '&mtID='+ LTRIM(RTRIM(STR(@SurveyMemberTypeID)))      
      
          SELECT @ClientSurveyMasterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.30daysAfterClientHire' AND CompanyID = 1                    
          SELECT @ClientSurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WHERE SurveyMemberTypeName = 'Candidate'      
                
          SET @clientqs= @clientqs + '&smID='+ LTRIM(RTRIM(STR(@ClientSurveyMasterID)))      
          SET @clientqs= @clientqs + '&mtID='+ LTRIM(RTRIM(STR(@ClientSurveyMemberTypeID)))      
                
         END      
         ELSE IF DATEDIFF(day, @EmploymentStartDate, GETDATE()) <= 60      
         BEGIN      
          SELECT @EmailBodyCandidate=ViewContent,@EmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/CelebratingYourSecondMonthMilestone.cshtml' AND CompanyID = 1      
          SELECT @EmailBodyClient=ViewContent,@ClientEmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/CelebratingTwoMonthsofProductiveCollaborationwithConsultantName.cshtml' AND CompanyID = 1      
                          
          SELECT @SurveyMasterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.60daysAfterConsultantHire' AND CompanyID = 1                    
          SELECT @SurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WHERE SurveyMemberTypeName = 'Candidate'      
      
          SET @qs= @qs + '&smID='+ LTRIM(RTRIM(STR(@SurveyMasterID)))      
          SET @qs= @qs + '&mtID='+ LTRIM(RTRIM(STR(@SurveyMemberTypeID)))      
      
          SELECT @ClientSurveyMasterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.60daysAfterClientHire' AND CompanyID = 1                    
          SELECT @ClientSurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WHERE SurveyMemberTypeName = 'Candidate'      
                
          SET @clientqs= @clientqs + '&smID='+ LTRIM(RTRIM(STR(@ClientSurveyMasterID)))      
          SET @clientqs= @clientqs + '&mtID='+ LTRIM(RTRIM(STR(@ClientSurveyMemberTypeID)))      
         END      
         ELSE IF DATEDIFF(day, @EmploymentStartDate, GETDATE()) <= 90      
         BEGIN      
          SELECT @EmailBodyCandidate=ViewContent,@EmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/CongratulationsonYour90DayMilestone.cshtml' AND CompanyID = 1      
          SELECT @EmailBodyClient=ViewContent,@ClientEmailSubjects = ViewName FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/Celebrating90DaysofSuccessfulCollaborationwithConsultantName.cshtml' AND CompanyID = 1      
                          
          SELECT @SurveyMasterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.90daysAfterConsultantHire' AND CompanyID = 1                    
          SELECT @SurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WHERE SurveyMemberTypeName = 'Candidate'      
      
          SET @qs= @qs + '&smID='+ LTRIM(RTRIM(STR(@SurveyMasterID)))      
          SET @qs= @qs + '&mtID='+ LTRIM(RTRIM(STR(@SurveyMemberTypeID)))      
      
          SELECT @ClientSurveyMasterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.90daysAfterCLientHire' AND CompanyID = 1                    
          SELECT @ClientSurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WHERE SurveyMemberTypeName = 'Candidate'      
                
          SET @clientqs= @clientqs + '&smID='+ LTRIM(RTRIM(STR(@ClientSurveyMasterID)))      
          SET @clientqs= @clientqs + '&mtID='+ LTRIM(RTRIM(STR(@ClientSurveyMemberTypeID)))      
         END      
               
         SET @EmailSubjects = REPLACE(@EmailSubjects,'#CompanyName#',ISNULL(@ClientName,''))       
         SET @ClientEmailSubjects = REPLACE(@ClientEmailSubjects,'#ConsultantName#',ISNULL(@CandidateName,''))       
      
         SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#CandidateName#',ISNULL(@CandidateName,''))       
         SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#CompanyName#',ISNULL(@ClientName,''))      
         SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#ClientCompanyName#',ISNULL(@ClientName,''))      
         SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#ConsultantName#',ISNULL(@CandidateName,''))      
   SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#ClientName#',ISNULL(@ClientName,''))     
      
         SET @EmailBodyClient = REPLACE(@EmailBodyClient,'#CandidateName#',ISNULL(@CandidateName,''))       
         SET @EmailBodyClient = REPLACE(@EmailBodyClient,'#CompanyName#',ISNULL(@ClientName,''))      
         SET @EmailBodyClient = REPLACE(@EmailBodyClient,'#ClientCompanyName#',ISNULL(@ClientName,''))      
         SET @EmailBodyClient = REPLACE(@EmailBodyClient,'#ConsultantName#',ISNULL(@CandidateName,''))     
   SET @EmailBodyClient = REPLACE(@EmailBodyClient,'#ClientName#',ISNULL(@ClientName,''))     
       
  
      
         SET @qs = @qs + '&uID=' +LTRIM(RTRIM(STR(55)))      
         SET @qs = @qs + '&typeID=' +LTRIM(RTRIM(STR(2)))      
         SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))       
         SET @SiteUrl=@SiteUrl+@ActionName+@encoded       
      
         --Client Survey Link      
         SET @clientqs = @clientqs + '&uID=' +LTRIM(RTRIM(STR(55)))      
         SET @clientqs = @clientqs + '&typeID=' +LTRIM(RTRIM(STR(2)))      
         SELECT @clientencoded=dbo.UrlEncode([dbo].[AESEncrypt](@clientqs))       
         SET @SiteUrlClient=@SiteUrlClient+@ActionName+@clientencoded                
               
         IF DATEDIFF(day, @EmploymentStartDate, GETDATE()) <= 30      
          BEGIN      
           SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#candidatesurveyformfirstmonthformUrl#',ISNULL(@SiteUrl,''))      
           SET @EmailBodyClient=REPLACE(@EmailBodyClient,'#clientsurveyformfirstmonthformUrl#',ISNULL(@SiteUrlClient,''))                
          END      
         ELSE IF DATEDIFF(day, @EmploymentStartDate, GETDATE()) <= 60      
          BEGIN      
           SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#candidatesurveyformsecondmonthformUrl#',ISNULL(@SiteUrl,''))      
           SET @EmailBodyClient=REPLACE(@EmailBodyClient,'#clientsurveyformsecondmonthformUrl#',ISNULL(@SiteUrlClient,''))      
          END      
         ELSE IF DATEDIFF(day, @EmploymentStartDate, GETDATE()) <= 90      
          BEGIN      
           SET @EmailBodyCandidate=REPLACE(@EmailBodyCandidate,'#candidatesurveyformthirdmonthformUrl#',ISNULL(@SiteUrl,''))      
           SET @EmailBodyClient=REPLACE(@EmailBodyClient,'#clientsurveyformthirdmonthformUrl#',ISNULL(@SiteUrlClient,''))      
          END      
      
                                 IF(@CandidateID <> 0)      
                                        BEGIN      
           DECLARE @ATTACH AS Beta_AttachmentType;      
      
                                               EXEC [dbo].[Beta_usp_IU_EmailToCandidate]      
              @FromEmailID = 1,      
              @EmailTo = @EmailTo,      
              @EmailSubject = @EmailSubjects,      
              @EmailBody = @EmailBodyCandidate,      
              @EmailSentTypeID = 1,      
              @CandidateID = @CandidateID,      
              @RequirementID = NULL,      
              @UserID = 55,      
              @EmailReceiveFromSvcID = NULL,      
              @EmailStatusID = NULL,      
              @IsInstantMail = 0,      
              @CompanyID = 1,      
              @ATTACH = @ATTACH;                  
           END      
      
         IF(@ClientHMEmail IS NOT NULL)      
          BEGIN      
           DECLARE @ClientATTACH AS Beta_AttachmentType;      
      
           EXEC [dbo].[Beta_usp_IU_EmailToCandidate]      
            @FromEmailID = 1,      
            @EmailTo = @ClientHMEmail,      
            @EmailSubject = @ClientEmailSubjects,      
            @EmailBody = @EmailBodyClient,      
            @EmailSentTypeID = 1,      
            @CandidateID = @CandidateID,      
            @RequirementID = NULL,      
            @UserID = 55,      
            @EmailReceiveFromSvcID = NULL,      
            @EmailStatusID = NULL,      
            @IsInstantMail = 0,      
            @CompanyID = 1,      
            @ATTACH = @ClientATTACH;      
          END      
      
                                 SET @CandidateID = 0      
      
                                 SET @maxCan = @maxCan - 1      
                           END      
      
  SET NOCOUNT OFF      
 END TRY             
 BEGIN CATCH      
   EXEC uspErrorHandling      
 END CATCH;      
END

GO

