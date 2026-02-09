CREATE PROCEDURE [Beta_usp_IU_ConflictOfInterestQuestionnaire] 
-- =============================================   
-- Author  : Shailesh Desai   
-- Create date : 05/Feb/2024   
-- Description : Insert or update Boieng Client Questions Response   
/*   
    S.NO        Date            Name				Description    
    1           09/08/2024      Srishti Gaur        Added a column name SubsidiaryName  -- CABID:10734
	2		    22 Apr 2025		Vaibhavi Raval		Replace SP-ATS URL -> TA-ATS URL
*/  
-- =============================================   
@SelectionID int = 0,   
@IScurrentjobdutiesinvolveBoeing bit = 0,   
@CurrentjobdutiesinvolveBoeingComment varchar(2000)  = NULL,   
@ISactiveduty bit = 0,   
@ISNationalGuardattherank bit = 0,   
@ISemployeeatagradeequivalent bit = 0,   
@ISFederalCivilService bit = 0,   
@ISadvisoryboard bit = 0,   
@ISSafetyInspector bit = 0,   
@ISNoneoftheAbove bit = 0,   
@governmentAgencyNameq2 varchar(2000)  = NULL,   
@positionLastFiveYearsq2 varchar(2000)  = NULL,   
@employmentDatesLastFiveYearsq2 varchar(2000)  = NULL,   
@rankOrPayGradeLastFiveYearsq2 varchar(2000)  = NULL,   
@positionDescriptionq2 varchar(2000)  = NULL,   
@employmentSeparationDateq2 varchar(2000)  = NULL,   
@ISofficialCapacityEmploymentLastFiveYears bit = 0,   
@ISCurrentPositionq3 bit = 0,   
@governmentAgencyNameq3 varchar(2000)  = NULL,   
@positionLastFiveYearsq3 varchar(2000)  = NULL,   
@employmentDatesLastFiveYearsq3 varchar(2000)  = NULL,   
@rankOrPayGradeLastFiveYearsq3 varchar(2000)  = NULL,   
@positionDescriptionq3 varchar(2000)  = NULL,   
@boeingDecisionAuthorityq3 varchar(2000)  = NULL,   
@ISnonUSAirlineManagerExecutive bit = 0,   
@aircraftHoldingCompanyNameq4 varchar(2000)  = NULL,   
@positionOrTitleq4 varchar(2000)  = NULL,   
@employmentDatesLastTwoYearsq4 varchar(2000)  = NULL,   
@positionDescriptionq4 varchar(2000)  = NULL,   
@boeingDecisionAuthorityq4 varchar(2000)  = NULL,   
@ISfamilyMemberCurrentlyWorking bit = 0,   
@familyMemberNameq5 varchar(2000)  = NULL,   
@nonUSGovernmentEntityNameq5 varchar(2000)  = NULL,   
@familyMemberTitleq5 varchar(2000)  = NULL,   
@familyMemberRelationshipToYouq5 varchar(2000)  = NULL,   
@positionDescriptionq5 varchar(2000)  = NULL,   
@familyMemberBoeingDecisionAuthorityq5 varchar(2000)  = NULL,   
@ISdeloitteEmploymentLastThreeYearsq6 bit = 0,   
@deloitteEmployeesq6 varchar(2000)  = NULL,   
@familyMemberRelationshipToYouq6 varchar(2000)  = NULL,   
@positionsTitlesLevelsq6 varchar(2000)  = NULL,   
@startAndEndDateq6 varchar(2000)  = NULL,   
@ProfessionalServicesDescriptionq6 varchar(2000)  = NULL,   
@assignmentDiscoveryMethodq6 varchar(2000)  = NULL,   
@UserID int = 0,   
@CompanyID tinyint = 0,   
@SubsidiaryName varchar(2000)  = NULL   
AS   
BEGIN   
 BEGIN TRY   
  SET NOCOUNT ON;   
   
  DECLARE @ID INT   
   
  IF @SelectionID <> 0   
   BEGIN   
    IF NOT EXISTS(SELECT 1 FROM ConflictOfInterestQuestionnaire  WITH(NOLOCK) WHERE SelectionID=@SelectionID)   
     BEGIN   
      INSERT INTO [dbo].ConflictOfInterestQuestionnaire (   
        SelectionID   
        ,IScurrentjobdutiesinvolveBoeing   
        ,CurrentjobdutiesinvolveBoeingComment   
        ,ISactiveduty   
        ,ISNationalGuardattherank   
        ,ISemployeeatagradeequivalent   
        ,ISFederalCivilService   
        ,ISadvisoryboard   
        ,ISSafetyInspector   
        ,ISNoneoftheAbove   
        ,governmentAgencyNameq2   
        ,positionLastFiveYearsq2   
        ,employmentDatesLastFiveYearsq2   
        ,rankOrPayGradeLastFiveYearsq2   
        ,positionDescriptionq2   
        ,employmentSeparationDateq2   
        ,ISofficialCapacityEmploymentLastFiveYears   
        ,ISCurrentPositionq3   
        ,governmentAgencyNameq3   
        ,positionLastFiveYearsq3   
        ,employmentDatesLastFiveYearsq3   
        ,rankOrPayGradeLastFiveYearsq3   
        ,positionDescriptionq3   
        ,boeingDecisionAuthorityq3   
        ,ISnonUSAirlineManagerExecutive   
        ,aircraftHoldingCompanyNameq4   
        ,positionOrTitleq4   
        ,employmentDatesLastTwoYearsq4   
        ,positionDescriptionq4   
        ,boeingDecisionAuthorityq4   
        ,ISfamilyMemberCurrentlyWorking   
        ,familyMemberNameq5   
        ,nonUSGovernmentEntityNameq5   
        ,familyMemberTitleq5   
        ,familyMemberRelationshipToYouq5   
        ,positionDescriptionq5   
        ,familyMemberBoeingDecisionAuthorityq5   
        ,ISdeloitteEmploymentLastThreeYearsq6   
        ,deloitteEmployeesq6   
        ,familyMemberRelationshipToYouq6   
        ,positionsTitlesLevelsq6   
        ,startAndEndDateq6   
        ,ProfessionalServicesDescriptionq6   
        ,assignmentDiscoveryMethodq6   
        ,CreatedBy   
        ,CreatedDate   
        ,CompanyID   
        ,SubsidiaryName  
       )   
      VALUES (   
        @SelectionID   
        ,@IScurrentjobdutiesinvolveBoeing   
        ,@CurrentjobdutiesinvolveBoeingComment   
        ,@ISactiveduty   
        ,@ISNationalGuardattherank   
        ,@ISemployeeatagradeequivalent   
        ,@ISFederalCivilService   
        ,@ISadvisoryboard   
        ,@ISSafetyInspector   
        ,@ISNoneoftheAbove   
        ,@governmentAgencyNameq2   
        ,@positionLastFiveYearsq2   
        ,@employmentDatesLastFiveYearsq2   
        ,@rankOrPayGradeLastFiveYearsq2   
        ,@positionDescriptionq2   
        ,@employmentSeparationDateq2   
        ,@ISofficialCapacityEmploymentLastFiveYears   
        ,@ISCurrentPositionq3   
        ,@governmentAgencyNameq3   
        ,@positionLastFiveYearsq3   
        ,@employmentDatesLastFiveYearsq3   
        ,@rankOrPayGradeLastFiveYearsq3   
        ,@positionDescriptionq3   
        ,@boeingDecisionAuthorityq3   
        ,@ISnonUSAirlineManagerExecutive   
        ,@aircraftHoldingCompanyNameq4   
        ,@positionOrTitleq4   
        ,@employmentDatesLastTwoYearsq4   
        ,@positionDescriptionq4   
        ,@boeingDecisionAuthorityq4   
        ,@ISfamilyMemberCurrentlyWorking   
        ,@familyMemberNameq5   
        ,@nonUSGovernmentEntityNameq5   
        ,@familyMemberTitleq5   
        ,@familyMemberRelationshipToYouq5   
        ,@positionDescriptionq5   
        ,@familyMemberBoeingDecisionAuthorityq5   
        ,@ISdeloitteEmploymentLastThreeYearsq6   
        ,@deloitteEmployeesq6   
        ,@familyMemberRelationshipToYouq6   
        ,@positionsTitlesLevelsq6   
        ,@startAndEndDateq6   
        ,@ProfessionalServicesDescriptionq6   
        ,@assignmentDiscoveryMethodq6   
        ,@UserID   
        ,GETDATE()   
        ,@CompanyID   
        ,@SubsidiaryName  
       )         
     END   
    ELSE   
     BEGIN   
      Update ConflictOfInterestQuestionnaire    
      SET SelectionID = @SelectionID   
        ,IScurrentjobdutiesinvolveBoeing = @IScurrentjobdutiesinvolveBoeing   
        ,CurrentjobdutiesinvolveBoeingComment = @CurrentjobdutiesinvolveBoeingComment   
        ,ISactiveduty = @ISactiveduty   
        ,ISNationalGuardattherank = @ISNationalGuardattherank   
        ,ISemployeeatagradeequivalent = @ISemployeeatagradeequivalent   
        ,ISFederalCivilService = @ISFederalCivilService   
        ,ISadvisoryboard = @ISadvisoryboard   
        ,ISSafetyInspector = @ISSafetyInspector   
        ,ISNoneoftheAbove = @ISNoneoftheAbove   
        ,governmentAgencyNameq2 = @governmentAgencyNameq2   
        ,positionLastFiveYearsq2 = @positionLastFiveYearsq2   
        ,employmentDatesLastFiveYearsq2 = @employmentDatesLastFiveYearsq2   
        ,rankOrPayGradeLastFiveYearsq2 = @rankOrPayGradeLastFiveYearsq2   
        ,positionDescriptionq2 = @positionDescriptionq2   
        ,employmentSeparationDateq2 = @employmentSeparationDateq2   
        ,ISofficialCapacityEmploymentLastFiveYears = @ISofficialCapacityEmploymentLastFiveYears   
        ,ISCurrentPositionq3 = @ISCurrentPositionq3   
        ,governmentAgencyNameq3 = @governmentAgencyNameq3   
        ,positionLastFiveYearsq3 = @positionLastFiveYearsq3   
        ,employmentDatesLastFiveYearsq3 = @employmentDatesLastFiveYearsq3   
        ,rankOrPayGradeLastFiveYearsq3 = @rankOrPayGradeLastFiveYearsq3   
        ,positionDescriptionq3 = @positionDescriptionq3   
        ,boeingDecisionAuthorityq3 = @boeingDecisionAuthorityq3   
        ,ISnonUSAirlineManagerExecutive = @ISnonUSAirlineManagerExecutive   
        ,aircraftHoldingCompanyNameq4 = @aircraftHoldingCompanyNameq4   
        ,positionOrTitleq4 = @positionOrTitleq4   
        ,employmentDatesLastTwoYearsq4 = @employmentDatesLastTwoYearsq4   
        ,positionDescriptionq4 = @positionDescriptionq4   
        ,boeingDecisionAuthorityq4 = @boeingDecisionAuthorityq4   
        ,ISfamilyMemberCurrentlyWorking = @ISfamilyMemberCurrentlyWorking   
        ,familyMemberNameq5 = @familyMemberNameq5   
        ,nonUSGovernmentEntityNameq5 = @nonUSGovernmentEntityNameq5   
        ,familyMemberTitleq5 = @familyMemberTitleq5   
        ,familyMemberRelationshipToYouq5 = @familyMemberRelationshipToYouq5   
        ,positionDescriptionq5 = @positionDescriptionq5   
        ,familyMemberBoeingDecisionAuthorityq5 = @familyMemberBoeingDecisionAuthorityq5   
        ,ISdeloitteEmploymentLastThreeYearsq6 = @ISdeloitteEmploymentLastThreeYearsq6   
        ,deloitteEmployeesq6= @deloitteEmployeesq6   
        ,familyMemberRelationshipToYouq6 = @familyMemberRelationshipToYouq6   
        ,positionsTitlesLevelsq6 = @positionsTitlesLevelsq6   
        ,startAndEndDateq6 = @startAndEndDateq6   
        ,ProfessionalServicesDescriptionq6 = @ProfessionalServicesDescriptionq6   
        ,assignmentDiscoveryMethodq6 = @assignmentDiscoveryMethodq6   
        ,ModifiedBy = @UserID   
        ,ModifiedDate = GETDATE()   
        ,CompanyID = @CompanyID   
        ,SubsidiaryName = @SubsidiaryName        
      WHERE SelectionID=@SelectionID AND CompanyID=@CompanyID   
     END    
       
  DECLARE @EmailBody VARCHAR(MAX)=NULL   
  DECLARE @EmailSubject VARCHAR(200)=NULL   
  DECLARE @FromEmailID INT=0   
     
  DECLARE @CandidateName VARCHAR(150)=NULL   
  DECLARE @ClientName VARCHAR(250)=NULL   
  DECLARE @LastName VARCHAR(150)=NULL   
  DECLARE @CandidateEmail VARCHAR(255)=NULL   
  DECLARE @RequirementID INT=0   
  DECLARE @CandidateID INT=0   
  DECLARE @RequirementCode VARCHAR(100)=NULL   
  DECLARE @RequirementJobTitle VARCHAR(150)=NULL     
     
  DECLARE @TLMEmail VARCHAR(255)=NULL   
  DECLARE @AMEmail VARCHAR(255)=NULL       
  DECLARE @TREmail VARCHAR(1500)=NULL   
  DECLARE @SDMEmail VARCHAR(1500)=NULL   
  DECLARE @SourceProsUrl VARCHAR(500)= NULL;   
   
  --SELECT @SourceProsUrl = KeyValue   
  --    FROM AppConfig  WITH(NOLOCK)   
  --    WHERE CompanyID = 1   
  --       AND KeyText = 'SiteURL';   
   
	SELECT @SourceProsUrl = KeyValue    
				 FROM AppConfig    
				WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL';

  DECLARE @SourceProsSupportEmail VARCHAR(500)= NULL;   
   
  SELECT @SourceProsSupportEmail = KeyValue   
      FROM AppConfig  WITH(NOLOCK)   
      WHERE CompanyID = 1   
         AND KeyText = 'RCI.Common.FromEmail';   
   
  SELECT  @CandidateID=s.CandidateID   
   ,@CandidateName=CONCAT( FirstName,' ', ISNULL(LastName,' '))    
   ,@LastName=ISNULL(CM.LastName,'')   
   ,@CandidateEmail=cm.Email   
   ,@ClientName = CLM.ClientName   
   ,@SelectionID=S.SelectionID      
   ,@AMEmail=AccountManager.UserEmail   
   ,@TLMEmail=TeamLead.UserEmail   
   ,@SDMEmail=SDMuser.UserEmail      
   ,@FromEmailID=FM.FromEmailID   
   ,@RequirementID = RM.RequirementID   
   ,@RequirementCode=CASE WHEN CLM.ClientID in(106,227) THEN ----106,227 SET LIVE   
    CASE WHEN RM.ClientJobCode IS NOT NULL OR RM.ClientJobCode<>'' THEN 'PWR'+ISNULL(RM.ClientJobCode,'')    
     ELSE    
      RM.RequirementCode    
     END      
    WHEN CLM.ClientID IN (39,217,270,345,191,190) THEN    
     ISNULL(RM.ClientJobCode,RM.RequirementCode)   
    ELSE   
     RM.RequirementCode   
    END    
   ,@RequirementJobTitle=ISNULL(jtlm.JobTitleText ,'--')   
   ,@TREmail = (SELECT STUFF((      
    Select ';'+ FEM.Email from RequirementAssignTxn RAT WITH(NOLOCK)   
    LEFT JOIN UserMaster TR WITH(NOLOCK) ON RAT.UserID=TR.UserID   
    LEFT JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID=TR.UserID   
       AND UCT.ClientAccountTypeID=Clm.ClientAccountTypeID   
    LEFT JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=UCT.FromEmailID         
    LEFT JOIN ClientAccountType CAT WITH(NOLOCK) ON CAT.ClientAccountTypeID=CLM.ClientAccountTypeID   
    WHERE rat.RequirementID=s.RequirementID and rat.IsRequirementAssignedActive=1 and tr.IsActive=1   
    FOR XML PATH('')   
    ),1,1,''))   
 FROM Selection S  WITH (NOLOCK)    
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID   
  INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID   
  INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID     
  LEFT OUTER JOIN JobTitleMaster jtlm WITH(NOLOCK) ON jtlm.JobTitleID=rm.JobTitleID     
  LEFT JOIN RequirementUserTxn RMUSER WITH(NOLOCK) ON RMUSER.RequirementID=rm.RequirementID   
  LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON RMUSER.TeamLead=TeamLead.UserID   
  LEFT JOIN UserMaster SDMuser WITH(NOLOCK) ON SDMuser.UserID=RMUSER.SDMID   
  LEFT JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID=TeamLead.UserID   
   AND UCT.ClientAccountTypeID=Clm.ClientAccountTypeID   
  LEFT JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=UCT.FromEmailID   
  LEFT JOIN UserMaster AccountManager WITH(NOLOCK) ON RMUSER.AccountManager=AccountManager.UserID   
  LEFT JOIN ClientAccountType CAT WITH(NOLOCK) ON CAT.ClientAccountTypeID=CLM.ClientAccountTypeID   
  LEFT JOIN (SELECT FEM.ClientAccountTypeID, FEM.FromEmailID,FEM.Email FROM FromEmailMaster FEM WITH(NOLOCK) WHERE FromEmailID IN(1,17,339)   
   ) FM on FM.ClientAccountTypeID=CLM.ClientAccountTypeID   
  WHERE s.SelectionID=@SelectionID      
  AND S.CompanyID=@CompanyID   
         
    SET @EmailSubject = @ClientName + ' Conflict of Interest Form Received - ' + @CandidateName   
    SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK)    
    WHERE ViewPath='/Views/MailTemplate/ConflictofInterestQuestionnaire.cshtml'   
     AND CompanyID=@CompanyID   
       
    IF @TLMEmail IS NOT NULL AND @TLMEmail<>''   
     BEGIN    
      IF LEN(@SDMEmail)>0   
       BEGIN   
        SET @TLMEmail=@TLMEmail+';' +ISNULL(@AMEmail,'')+';'+@SDMEmail   
       END   
      ELSE   
       BEGIN   
        SET @TLMEmail=@TLMEmail+';' +ISNULL(@AMEmail,'')   
       END   
     END   
    ELSE   
     BEGIN   
      IF LEN(@SDMEmail)>0   
       BEGIN   
        SET @TLMEmail=ISNULL(@AMEmail,@SourceProsSupportEmail)+';'+@SDMEmail   
       END   
      ELSE   
       BEGIN   
        SET @TLMEmail=ISNULL(@AMEmail,@SourceProsSupportEmail)   
       END   
     END   
    IF @TREmail <> '' AND @TREmail IS NOT NULL   
        BEGIN   
        SET @TLMEmail = @TLMEmail + ';' + @TREmail   
        END   
   
    DECLARE @EmailText VARCHAR(MAX)   
    SET @EmailText=@EmailBody   
           
    SET @EmailText = REPLACE(@EmailText, '#CandidateURL#', @SourceProsUrl+'TalentManagement/Candidate/Details/'+LTRIM(RTRIM(STR(@CandidateID))));   
    SET @EmailText = REPLACE(@EmailText, '#RequirementURL#', @SourceProsUrl+'TalentManagement/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));   
    SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));          
    SET @EmailText = REPLACE(@EmailText, '#JobCode#', @RequirementCode);   
    SET @EmailText = REPLACE(@EmailText, '#JobTitle#', @RequirementJobTitle);   
       
   
    SELECT CandidateID=@CandidateID       
    ,EmailSubject=@EmailSubject   
    ,EmailBody=@EmailText   
    ,EmailTo=@TLMEmail   
    ,CCTo=@CandidateEmail   
    ,EmailSentTypeID=1       
    ,FromEmailID=@FromEmailID   
       
   END      
 END TRY   
   
 BEGIN CATCH   
  EXEC dbo.Usperrorhandling   
 END CATCH;   
END

GO

