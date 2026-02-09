CREATE PROCEDURE [Beta_usp_AfterTerminateStartCobraProcess_Notification_ToUser] 
    
/*    
Author  : Shailesh Desai    
Created On : Aug/08/2021    
Description : Notification Details for Terminate Start Cobra Process to User...............    
Parameters : EXEC  [dbo].[Beta_usp_AfterTerminateStartCobraProcess_Notification_ToUser] 584266,0,1    
-- =============================================  
-- Change History   
-- No		Date		Author			Desc  
-- 1		22 Apr 2025 Haresh Kyada	Replace SP-ATS URL -> TA-ATS URL
*/    
    
@CandidateID INT     = 0,    
@CompanyID   TINYINT = 0,    
@OfferAccepetedID INT=0    
AS    
     BEGIN    
         BEGIN TRY        
             SET NOCOUNT ON;    
            
     DECLARE @EmailBody VARCHAR(MAX)= NULL;    
     DECLARE @FromEmailID INT= 0;    
     DECLARE @CurrentUserEmail VARCHAR(255)= NULL;    
     DECLARE @CurrentUserName VARCHAR(50)= '';    
     SELECT @FromEmailID = FM.FromEmailID,    
      @CurrentUserEmail = FM.Email,    
      @CurrentUserName = UM.DisplayUserName    
     FROM UserMaster UM WITH (NOLOCK)    
     INNER JOIN UserCompanyTxn uTxn WITH (NOLOCK)     
      ON uTxn.UserID = UM.UserID AND UTxn.ClientAccountTypeID = 1    
     INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON FM.FromEmailID=uTxn.FromEmailID    
      AND FM.IsActive = 1    
      AND FM.ClientAccountTypeID = 1    
     WHERE um.UserID = 55    
      AND UM.CompanyID = @CompanyID;    
                 
      DECLARE @CandidateName VARCHAR(250)= NULL;    
      DECLARE @JobCode VARCHAR(250)= NULL;    
      DECLARE @ClientName VARCHAR(150)= NULL;    
      DECLARE @Subject VARCHAR(250)= NULL;    
      DECLARE @EmailTo VARCHAR(1000)= NULL;    
      DECLARE @EmailCC VARCHAR(1000)= NULL;    
      DECLARE @SourceProsUrl VARCHAR(500)= NULL;    
      DECLARE @RequirementID INT= 0;    
      DECLARE @SelectionID INT= 0;    
      DECLARE @tableHTML nvarchar(max)    
      DECLARE @Table NVARCHAR(MAX) = ''    
                     
    
     SELECT @EmailTo = KeyValue    
      FROM AppConfig    
      WHERE CompanyID = 1    
         AND KeyText = 'Notification.CobraProcess.EmailTo';    
    
      SELECT @SourceProsUrl = KeyValue    
      FROM AppConfig    
      WHERE CompanyID = 1    
         AND KeyText = 'TalentArbor.SiteURL';    
               
      DECLARE @EID INT= 0;    
         
      SELECT TOP 1 @CandidateName =ISNULL( NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''),'--'),    
                          @ClientName = ISNULL(CL.ClientName,'--'),    
                          @RequirementID = RM.RequirementID,    
                          @JobCode = ISNULL(RM.RequirementCode,'--'),    
        @SelectionID = SS.SelectionID    
                          --@EmailTo = CONCAT(ISNULL(UMAM.UserEmail,''), ';', ISNULL(UMTL.UserEmail,''), ';', ISNULL(UMSDM.UserEmail, ''), ';', ISNULL(BDMUM.UserEmail, ''))    
      FROM OfferAcceptedMaster OAM WITH (NOLOCK)    
      INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedID = oam.OfferAcceptedID    
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                    AND MS.ActionTaken = 7    
      INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
      INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
      INNER JOIN RequirementMaster RM WITH (NOLOCK) ON SS.RequirementID = RM.RequirementID    
      LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
      LEFT JOIN UserMaster UMAM WITH (NOLOCK) ON UMAM.UserID = RUT.AccountManager    
      LEFT JOIN UserMaster UMTL WITH (NOLOCK) ON UMTL.UserID = RUT.TeamLead    
      LEFT JOIN UserMaster UMSDM WITH (NOLOCK) ON UMSDM.UserID = RUT.SDMID    
      INNER JOIN ClientMaster CL WITH (NOLOCK) ON CL.ClientID = RM.ClientID    
      LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH (NOLOCK) ON RBDM.RequirementID = RM.RequirementID    
      LEFT JOIN UserMaster BDMUM WITH (NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID    
      WHERE oam.HiringStatusID = 2    
      AND OAM.OfferAcceptedID = @OfferAccepetedID ;    
               
    
     SELECT CPT.CandidatePlanTxnID        
       ,HIM.HealthInsuranceName     
       ,CPT.CreatedDate    
       ,CASE WHEN CPT.IsEnrollorDecline > 0 THEN 'Enrolled' ELSE 'Declined' END AS PlanType    
       ,CPT.CandidateID    
       ,CPT.SelectionID    
     INTO #tmp    
     FROM CandidatePlanTxn CPT WITH(NOLOCK)    
     INNER JOIN InsurancePlan IP WITH(NOLOCK) ON IP.InsurancePlanID = CPT.InsurancePlanID    
     INNER JOIN InsuranceTypeMaster ITM  WITH(NOLOCK) ON ITM.InsuranceTypeID = IP.InsuranceTypeID    
     INNER JOIN HealthInsuranceMaster HIM  WITH(NOLOCK) ON HIM.HealthInsuranceID = IP.HealthInsuranceID    
     WHERE SelectionID = @SelectionID    
    
     IF (SELECT COUNT(1) FROM #tmp) > 0    
      BEGIN    
       SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +    
        '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST([CreatedDate] AS varchar(12))+ '</td>' +    
        '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CAST(HealthInsuranceName AS varchar(150)) + '</td>' +            
        '</tr>'    
       FROM #tmp    
       
       SET @tableHTML =    
        N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +    
        N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">    
        <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Date</th>    
        <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Insurance Name</th>            
        </tr>' + @Table + N'</table>'           
      END    
      
      DROP TABLE #tmp    
    
     SELECT @EmailBody = ViewContent    
     FROM ViewMaster WITH (NOLOCK)    
     WHERE ViewPath = '/Views/MailTemplate/Afterterminatestartcobraprocess.cshtml'    
      AND CompanyID = @CompanyID;    
    
     IF(@EmailBody IS NOT NULL)    
      BEGIN    
       DECLARE @EmailText VARCHAR(MAX);    
       SET @EmailText = @EmailBody;    
    
       SET @Subject = 'Start cobra process for ' + @CandidateName;    
    
       SET @EmailText = REPLACE(@EmailText, '#CandidateURL#', @SourceProsUrl+'TalentManagement/Candidate/Details/'+LTRIM(RTRIM(STR(@CandidateID))));    
       SET @EmailText = REPLACE(@EmailText, '#RequirementURL#', @SourceProsUrl+'TalentManagement/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));    
       SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));           
       SET @EmailText = REPLACE(@EmailText, '#JobCode#', @JobCode);    
       SET @EmailText = REPLACE(@EmailText, '#PlanDetails#', @tableHTML);    
           
    
       EXEC Beta_usp_IU_EmailNotificationToUser    
        @EmailTo,    
        null,    
        null,    
        @Subject,    
        @EmailText,    
        @FromEmailID,    
        55,    
        @CompanyID,    
        @EID OUTPUT;            
      END;    
        
       
    SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

