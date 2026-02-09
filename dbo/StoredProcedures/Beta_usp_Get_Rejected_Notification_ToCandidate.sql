        
CREATE PROCEDURE [Beta_usp_Get_Rejected_Notification_ToCandidate]         
/*        
Author  : HARESH KYADA        
Created On : 11/16/2018        
Description : Selection for Interview Schedule Notification Details...............        
Parameters : EXEC  [dbo].[Beta_usp_Get_Rejected_Notification_ToCandidate]         
 10949526,1081,1,0,0,2,1,1        
        
--Updated On : Jan 4 2023         
--Updated By : Sweta Rana        
-- Updated subject line from "Submission Rejection Email" to "Thanks For Your Interest!"         
-- Request from Sneha approved By krupa        
*/        
      
--Update History :-      
------------------------------------------------------------------------------------------------------      
--SrNo.                        UpdatedDate                    UpdatedBy                     Description      
--1          25-APR-2024       Shailesh Desai    Added Career Site Url in Template      
--2          16-July-2024       Shailesh Desai    CAB ID 10530      
--3          11-Sep-2024       Drashti Patel                 Remove ; error from CC field      
--4          13-Sep-2024       Brijesh                CAB 10768    
--5    03-Apr-2025  Srishti Gaur   Replacing career site url to ta   
    
@SelectionID INT = 0         
,@UserID INT=0        
,@ActionID INT=0        
,@ClientAccountTypeID INT=0        
,@RejectedID INT=0        
,@CompanyID TINYINT=0          
AS        
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON        
        
        
  DECLARE @EmailBody VARCHAR(max)=NULL        
  DECLARE @EmailSubject VARCHAR(200)=NULL        
  DECLARE @FromEmailID INT=0        
  DECLARE @Ext VARCHAR(5)=NULL        
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL        
  DECLARE @CurrentUserName VARCHAR(50)=''        
  DECLARE @LoginUserEmail VARCHAR(50)=''        
  DECLARE @UserCellNo VARCHAR(20)=NULL        
  DECLARE @UserWorkPhone VARCHAR(20)=NULL        
          
  --SELECT @Ext=Extension,        
  -- @FromEmailID=FM.FromEmailID,        
  -- @CurrentUserEmail=FM.Email,        
  -- @CurrentUserName=UM.DisplayUserName         
  -- ,@LoginUserEmail=um.UserEmail        
  -- ,@UserCellNo=um.CellPhone        
  --FROM UserMaster UM WITH(NOLOCK)        
  --INNER JOIN UserCompanyTxn uct WITH(NOLOCK)        
  -- ON uct.UserID=um.UserID         
  --INNER JOIN FromEmailMaster FM WITH(NOLOCK)        
  -- ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1             
  --WHERE UM.UserID=@UserID         
  -- AND uct.ClientAccountTypeID=@ClientAccountTypeID        
  -- AND UCT.CompanyID=@CompanyID        
        
  IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL        
                 BEGIN        
                     DROP TABLE #UserTemp;        
                 END;        
        
  CREATE TABLE #UserTemp        
  (        
           
   Extension VARCHAR(5),        
   FromEmailID INT,        
   CurrentUserEmail VARCHAR(255),        
   CurrentUserName VARCHAR(50),        
   LoginUserEmail VARCHAR(50),        
   UserCellNo VARCHAR(20),        
   UserWorkPhone VARCHAR(20),        
  )        
        
          
        
  INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID, @ClientAccountTypeID        
        
  SELECT         
   @Ext=Extension        
   ,@FromEmailID=FromEmailID        
   ,@CurrentUserEmail=CurrentUserEmail        
   ,@CurrentUserName=CurrentUserName         
   ,@LoginUserEmail=LoginUserEmail        
   ,@UserCellNo=UserCellNo        
   ,@UserWorkPhone=UserWorkPhone        
   FROM #UserTemp        
        
        
        
          
  DECLARE @CandidateName VARCHAR(150)=NULL        
  DECLARE @CandidateEmail VARCHAR(255)=NULL        
  DECLARE @RequirementCode VARCHAR(255)=NULL        
  DECLARE @RequirementID int=0        
  DECLARE @CandidateID INT=0          
  DECLARE @url VARCHAR(1000)=NULL        
  DECLARE @TREmail Varchar(MAX)=NULL      
 DECLARE @AMEmail Varchar(MAX)=NULL      
 DECLARE @TLMEmail Varchar(MAX)=NULL      
 DECLARE @SDMEmail Varchar(MAX)=NULL      
 DECLARE @DSDEmail Varchar(255)=NULL       DECLARE @DFEmail Varchar(255)=NULL      
        
  SELECT @url=KeyValue from AppConfig where KeyText='TalentArbor.SiteURL' AND CompanyID=@CompanyID        
  DECLARE @RangamCareerSiteUrl VARCHAR(500);        
  SELECT @RangamCareerSiteUrl = KeyValue FROM AppConfig WITH (NOLOCK) WHERE CompanyID = 1 AND KeyText = 'TalentArbor.JobSeeker.SiteURL';      
        
  SELECT  @CandidateID=s.CandidateID        
   ,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')         
   ,@CandidateEmail=cm.Email        
   ,@RequirementID=S.RequirementID        
   ,@RequirementCode=RMs.RequirementCode        
   ,@AMEmail=AccountManager.UserEmail      
 ,@TLMEmail=TeamLead.UserEmail      
 ,@SDMEmail=SDM.UserEmail      
 ,@DSDEmail=DSD.UserEmail      
 ,@DFEmail=DF.UserEmail      
 FROM Selection S  WITH (NOLOCK)         
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID        
  INNER JOIN RequirementMaster RMs WITH (NOLOCK) ON RMs.RequirementID=S.RequirementID        
  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID        
  INNER JOIN RejectedMaster RM WITH(NOLOCK) ON RM.MultipleSelectionID=Ms.MultipleSelectionID        
  LEFT OUTER JOIN RequirementUserTxn RMUSER WITH(NOLOCK) ON RMUSER.RequirementID=RMs.RequirementID      
  LEFT OUTER JOIN UserMaster TeamLead WITH(NOLOCK) ON RMUSER.TeamLead=TeamLead.UserID      
  LEFT OUTER JOIN UserMaster AccountManager WITH(NOLOCK) ON RMUSER.AccountManager=AccountManager.UserID      
  LEFT OUTER JOIN UserMaster SDM WITH(NOLOCK) ON RMUSER.SDMID=SDM.UserID        
  LEFT OUTER JOIN UserMaster DSD WITH(NOLOCK) ON RMUSER.DSDID=DSD.UserID      
  LEFT OUTER JOIN UserMaster DF WITH(NOLOCK) ON RMUSER.DirectorFulfillmentID=DF.UserID      
  WHERE RM.RejectedID=@RejectedID           
  AND S.CompanyID=@CompanyID        
        
        
        
  --Get Email Body text        
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/RejectionMailToCandidateSubmission.cshtml'        
   AND CompanyID=@CompanyID        
           
  IF(@EmailBody IS NOT NULL AND @ClientAccountTypeID=1 ) --at now rejection email only for rangam account        
   BEGIN        
    declare @reqCode varchar(50)        
    declare @EmailText varchar(max)       
 declare @CCTo varchar(max)      
    set @EmailText=@EmailBody        
       
       
   SET @CCTo = dbo.Beta_Udf_NormalizeEmailString(CONCAT(    
       ISNULL(@SDMEmail, ''), ';',    
       ISNULL(@TLMEmail, ''), ';',    
       ISNULL(@AMEmail, ''), ';',    
       ISNULL(@TREmail, ''), ';',    
       ISNULL(@DSDEmail, ''), ';',    
       ISNULL(@DFEmail, '')    
   ));    
    
    
    SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))        
    SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',ISNULL(@RequirementCode,''))        
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))        
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))        
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))        
 SET @EmailText=REPLACE(@EmailText,'#CareerSiteUrl#',@RangamCareerSiteUrl)        
    --SET @EmailText=REPLACE(@EmailText,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))        
    SET @EmailText=REPLACE(@EmailText,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)        
            
    SELECT CandidateID=@CandidateID        
     ,RequirementID=@RequirementID        
     ,EmailTo=@CandidateEmail        
     ,EmailSubject='Thanks For Your Interest!' -- Updated by sweta rana : 4 Jan 2023 -- Request from sneha approved by krupa        
     ,EmailBody=@EmailText        
  ,CCTo=@CCTo       
     ,EmailSentTypeID=1 --general EMail to candidate        
     ,EmailForward=@CurrentUserEmail        
     ,FromEmailID=@FromEmailID        
             
   END          
           
  SET NOCOUNT OFF        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

