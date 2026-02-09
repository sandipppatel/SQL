  
CREATE PROCEDURE [Beta_usp_Get_OffBoardRequest_Notification_ToUser]   
-- Author  : Sweta Rana  
-- CreatedOn : 24-7-2019  
-- Description : OffBoard Request all details with email template...............      
-- Parameters : EXEC  [dbo].[Beta_usp_Get_OffBoardRequest_Notification_ToUser] 1,127,27,1  
  
@CompanyID TINYINT = 0  
--,@CandidateID INT=0  
,@ContractorTerminationRequestID INT = 0  
,@OffBoardChecklistTxnID INT=0  
,@ClientAccountTypeID INT =0  
,@UserID INT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  
--==============USER INFORMATION ===========================  
  DECLARE @FromEmailID INT=0  
  DECLARE @Ext VARCHAR(5)=NULL  
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
  DECLARE @CurrentUserName VARCHAR(50)=''  
  DECLARE @LoginUserEmail VARCHAR(50)=''  
  DECLARE @UserCellNo VARCHAR(20)=NULL  
  
  SELECT @Ext=Extension,  
   @FromEmailID=FM.FromEmailID,  
   @CurrentUserEmail=FM.Email,  
   @CurrentUserName=UM.DisplayUserName   
   ,@LoginUserEmail=um.UserEmail  
   ,@UserCellNo=um.CellPhone  
  FROM UserMaster UM WITH(NOLOCK)  
  INNER JOIN UserCompanyTxn uct WITH(NOLOCK)  
   ON uct.UserID=um.UserID   
  INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
   ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1      
   WHERE UM.UserID=@UserID   
   AND uct.ClientAccountTypeID=@ClientAccountTypeID   
   AND uct.CompanyID=@CompanyID  
 --==============END OF USER INFO ===========================  
 DECLARE @CandidateName VARCHAR(100)  
 --DECLARE @CandidateEmail VARCHAR(100)  
 DECLARE @CandidateID INT=0  
 DECLARE @RequirementCode VARCHAR(100)  
 DECLARE @JobTitle VARCHAR(200)  
 --DECLARE @Client VARCHAR(200)  
 --DECLARE @Duration VARCHAR(120)  
 DECLARE @OrginalAssignmentEndDate Datetime  
 DECLARE @ActualAssignmentEndDate Datetime  
 DECLARE @ReasonForTermination Varchar(200)  
 DECLARE @Comments Varchar(500)  
 DECLARE @CandidateNotified Varchar(20)  
 DECLARE @NotifyDate Datetime  
 DECLARE @AdditionalInformation Varchar(20)  
 DECLARE @RequesterEmail Varchar(100)  
 DECLARE @Template VARCHAR(MAX)=NULL  
 DECLARE @SourceProsUrl varchar(500)=NULL  
 DECLARE @EOATxnID INT=NULL  
 DECLARE @RequirementID INT=NULL  
  
 IF(@ContractorTerminationRequestID > 0)  
 --================Set Varibale ===========================  
  
 SELECT @CandidateName=dbo.fnConvert_TitleCase(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')),  
  @CandidateID=CM.CandidateID,  
  @EOATxnID=EOATxn.EmploymentOATXNID,  
  @RequirementID=RM.RequirementID,  
  --@CandidateEmail=CM.Email,  
  @RequirementCode=RM.RequirementCode,  
  @JobTitle=JTM.JobTitleText,  
  --@Client=C.ClientName,  
  --@Duration=RM.RequirementDuration,  
  @OrginalAssignmentEndDate=CR.OriginalAssignmentEndDate,  
  @ActualAssignmentEndDate=CR.ActualAssignmentEndDate,  
  @Comments=CR.ReasonforTermination,  
  @ReasonForTermination=RTM.ReasonForTerminationText,  
  @NotifyDate=CR.NotifyDate,  
  @AdditionalInformation=CR.Notes,  
  --CandidateNotified=CASE WHEN CR.IsCandidateNotified=0 THEN 'NO' ELSE 'YES' END;  
  @RequesterEmail=UM.UserEmail  
 FROM OffBoardingChecklistTxn Obtxn WITH (NOLOCK)  
 RIGHT JOIN  ContractorTerminationRequest CR WITH (NOLOCK) ON Obtxn.ContractorTerminationRequestID=CR.ContractorTerminationRequestID  
 RIGHT JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON CR.EmploymentOATXNID=EOATxn.EmploymentOATXNID  
 RIGHT JOIN OfferAcceptedTXN  OATxn WITH(NOLOCK) ON EOATxn.OfferAcceptedTXNID=OATxn.OfferAcceptedTXNID  
 RIGHT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=OATxn.MultipleSelectionID  
 RIGHT JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID  
 RIGHT JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID  
 RIGHT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID  
 RIGHT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID  
 RIGHT JOIN ClientMaster C WITH (NOLOCK) ON  C.ClientID=RM.ClientID  
 RIGHT JOIN ReasonForTerminationMaster RTM WITH (NOLOCK) ON  RTM.ReasonForTerminationID=CR.ReasonforTerminationID  
 RIGHT JOIN UserMaster UM ON UM.UserID=Cr.CreatedBy  
 WHERE CR.ContractorTerminationRequestID=@ContractorTerminationRequestID  
 AND Obtxn.OffBoardingChecklistTxnID=@OffBoardChecklistTxnID  
  
 --EMAIL TEMPLATE  
    BEGIN  
      SELECT @Template=ViewContent  
      FROM ViewMaster WITH (NOLOCK)   
      WHERE ViewPath='/Views/MailTemplate/InternalOffBoardingRequestAccpetedNotification.cshtml' AND CompanyID=@CompanyID       
    END  
  
 IF @Template IS NOT NULL  
   BEGIN  
    SET @Template=REPLACE(@Template,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
     SET @Template=REPLACE(@Template,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
     SET @Template=REPLACE(@Template,'#UserName#',ISNULL(@CurrentUserName,''))  
     SET @Template=REPLACE(@Template,'#CandidateID#',ISNULL(@CandidateID,''))  
     SET @Template=REPLACE(@Template,'#CandidateName#',ISNULL(@CandidateName,''))  
     --SET @Template=REPLACE(@Template,'#Email#',ISNULL(@CandidateEmail,''))  
     SET @Template=REPLACE(@Template,'#JobCode#',ISNULL(@RequirementCode,''))  
     SET @Template=REPLACE(@Template,'#JobTitle#',ISNULL(@JobTitle,''))  
     --SET @Template=REPLACE(@Template,'#Client#',ISNULL(@Client,''))  
     --SET @Template=REPLACE(@Template,'#Duration#',ISNULL(@Duration,''))  
     SET @Template=REPLACE(@Template,'#OrginalAssignmentEndDate#',FORMAT(ISNULL(@OrginalAssignmentEndDate,''), 'MM/dd/yyyy'))  
     SET @Template=REPLACE(@Template,'#ActualAssignmentDate#',FORMAT(ISNULL(@ActualAssignmentEndDate,''), 'MM/dd/yyyy'))  
     SET @Template=REPLACE(@Template,'#ReasonForTermination#',ISNULL(@ReasonForTermination,''))  
     SET @Template=REPLACE(@Template,'#Comments#',ISNULL(@Comments,''))  
     SET @Template=REPLACE(@Template,'#NotifyDate#',FORMAT(ISNULL(@NotifyDate,''), 'MM/dd/yyyy'))  
     SET @Template=REPLACE(@Template,'#AdditionalInformation#',ISNULL(@AdditionalInformation,''))  
     SET @Template=REPLACE(@Template,'#CandidateNotified#',(CASE When CAST(@CandidateNotified AS VARCHAR(1)) = '0'  then 'No' ELSE 'Yes' END))  
       
      select @SourceProsUrl=KeyValue from AppConfig where CompanyID=1 and KeyText='TalentArbor.SiteURL'   
           
     SET @Template = REPLACE(@Template, '#CandidateURL#', @SourceProsUrl+'TalentManagement/Candidate/Details/'+ ltrim(rtrim(str(@CandidateID))));  
     SET @Template = REPLACE(@Template, '#OffBoardRequestURL#', @SourceProsUrl+'TalentManagement/RangamCares/TerminationRequest/'+ ltrim(rtrim(str(@EOATxnID)))+'?rd=11');  
     SET @Template = REPLACE(@Template, '#RequirementURL#', @SourceProsUrl+'TalentManagement/Requirement/Details/'+ ltrim(rtrim(str(@RequirementID))));  
       
      SELECT Obtxn.OffBoardingChecklistTxnID,  
      CR.ContractorTerminationRequestID,  
      CandidateName=@CandidateName       
      ,EmailSubject='Off Boarding Request Approval'   
      ,EmailBody=@Template  
      , EmailTo=@RequesterEmail  
      ,FromEmailID=@FromEmailID  
      ,FromEmail=@CurrentUserEmail  
      ,EmailCC = (SELECT STUFF((SELECT ';'+Emails FROM (          
       SELECT um.UserEmail AS Emails FROM UserMaster UM WITH(NOLOCK)  
       JOIN UserRoles UR WITH(NOLOCK) ON UM.UserID=UR.UserID  
       WHERE UR.RoleID=27  and isactive=1   
        ) users  
        FOR XML PATH('')  
        ), 1, 1, ''))  
      FROM OffBoardingChecklistTxn Obtxn WITH (NOLOCK)  
      RIGHT JOIN ContractorTerminationRequest CR WITH (NOLOCK) ON Obtxn.ContractorTerminationRequestID=CR.ContractorTerminationRequestID  
      WHERE CR.ContractorTerminationRequestID=@ContractorTerminationRequestID  
      AND Obtxn.OffBoardingChecklistTxnID=@OffBoardChecklistTxnID  
      AND CR.CompanyID=@CompanyID  
   END  
  
  
SET NOCOUNT OFF   
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

