CREATE PROCEDURE [dbo].[Beta_Usp_ConsultantStatrs_Notification_ToCandidate]  
-- =============================================  
-- Author  : Haresh Kyada   
-- Create date : 19-APR-2021  
-- Description : When Consultant First Day @ Job Email Sent @ 8:00 AM  
-- Parameters : Exec [Beta_Usp_ConsultantStatrs_Notification_ToCandidate]   
-- =============================================  
-- Add the parameters for the stored procedure here    
@OfferAcceptedID INT=0          
AS  
BEGIN  
 BEGIN TRY   
 SET NOCOUNT ON;   
  
  IF OBJECT_ID('tempdb..#TmpCandidate123')IS NOT NULL  
   BEGIN  
    DROP TABLE #TmpCandidate123  
   END  
  
  DECLARE @EmailToCandidateID INT= 0  
  ,@SiteUrlIn Varchar(250) = NULL   
  ,@SiteUrlNot Varchar(250) = NULL  
  ,@CandidateID INT= 0  
  ,@UserID INT = 0  
  ,@ClientAccountTypeID INT=0  
  ,@CompanyID INT=0  
  ,@GEmailBody varchar(max) = null  
  ,@GEmailTitle varchar(100) = null    
  
  SELECT top 1 ROW_NUMBER() OVER(ORDER BY CM.CandidateID) CNo  
   ,CM.CandidateID  
   ,CM.FirstName  
   ,CM.Email   
   ,CM.CompanyID  
   ,ISNULL(RUT.TeamLead,RUT.SDMID) as TeamLead  
   ,Client.ClientAccountTypeID as ClientAccountTypeID  
   ,RM.RequirementID  
   ,OAM.OfferAcceptedID  
  INTO #TmpCandidate123   
  FROM OfferAcceptedMaster OAM WITH(NOLOCK)  
   INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedID=oam.OfferAcceptedID  
   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7  
   INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID  
   INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=SS.CandidateID  
   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON SS.RequirementID=RM.RequirementID     
   INNER JOIN clientmaster Client WITH(NOLOCK) ON Client.ClientID=RM.ClientID     
   LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID     
  WHERE oam.HiringStatusID in (1,2)     
   AND rm.ClientID<>110  
   AND OAM.OfferAcceptedID=@OfferAcceptedID  
  
     
  SELECT @CandidateID = CandidateID  
   ,@UserID = TeamLead  
   ,@ClientAccountTypeID=ClientAccountTypeID  
   ,@CompanyID=CompanyID     
  From #TmpCandidate123  
  
    
  SELECT @GEmailBody = ViewContent, @GEmailTitle = ViewName  
  FROM ViewMaster WITH (NOLOCK)  
  WHERE ViewPath = '/Views/MailTemplate/HiredCandidateEmailForStart.cshtml' AND CompanyID = @CompanyID;  
  
  SELECT @SiteUrlIn=KeyValue,@SiteUrlNot=KeyValue FROM AppConfig WHERE KeyText='SiteURL.Old' AND CompanyID = @CompanyID  
  
    
  
  DECLARE @Ext VARCHAR(5)=NULL  
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
  DECLARE @CurrentUserName VARCHAR(50)=''  
  DECLARE @LoginUserEmail VARCHAR(50)=''  
  DECLARE @WorkPhone VARCHAR(20)=''  
  DECLARE @FromEmailID INT=0  
  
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
   ,@WorkPhone=UserWorkPhone  
   FROM #UserTemp  
  
  SET @GEmailBody =REPLACE(@GEmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
  SET @GEmailBody =REPLACE(@GEmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
  SET @GEmailBody =REPLACE(@GEmailBody,'#UserName#',ISNULL(@CurrentUserName,''))    
  SET @GEmailBody =REPLACE(@GEmailBody,'#UserDirectPhone#',CASE WHEN @WorkPhone IS NOT NULL AND @WorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@WorkPhone ELSE '' END)  
  
    
  
  DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL        
  
  SET @SiteUrlIn=@SiteUrlIn+'Acknowledge/CheckInStart?key=';  
  SET @SiteUrlNot=@SiteUrlNot+'Acknowledge/NotCheckIn?key=';  
  
  SET @qs='cID='+LTRIM(RTRIM(STR(@CandidateID)))  
  SET @qs=@qs+'&oaID='+ LTRIM(RTRIM(STR(@OfferAcceptedID)))  
      
  --SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))   
  --SELECT @encoded=[dbo].[AESEncrypt](@qs)   
  SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))  
  SET @SiteUrlIn=@SiteUrlIn+@encoded  
  SET @SiteUrlNot=@SiteUrlNot+@encoded  
  
   INSERT INTO [dbo].[EmailToCandidate]  
              ([FromEmailID],  
               [EmailTo],  
              [EmailSubject],  
              [EmailBody],  
              [EmailSentDate],  
              [EmailSentTypeID],  
              [RequirementID],  
              [UserID],  
              [CompanyID]  
              )  
   SELECT @FromEmailID,  
      -----'haresh@rangam.com;sandippatel@rangam.com;shaileshdesai@rangam.com;' , --Email,  
      Email,  
      @GEmailTitle,   
      REPLACE(REPLACE(REPLACE(@GEmailBody, '#CandidateName#', ISNULL(FirstName,isnull(Email,''))), '#CheckinURL#', isnull(@SiteUrlIn,'')),'#NotURL#', isnull(@SiteUrlNot,'')),          
      GETDATE(),  
      1,  
      RequirementID,  
      ISNULL(TeamLead , 55) TeamLead,  
      CompanyID  
   From #TmpCandidate123  
  
   SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');  
  
   IF @EmailToCandidateID > 0  
    BEGIN  
     INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID,CompanyID)    
     Select @EmailToCandidateID, CandidateID, CompanyID   
     From #TmpCandidate123   
                             
     EXEC Beta_usp_IU_Replica_EmailToCandidate @EmailToCandidateID;  
    END  
   DROP  TABLE #TmpCandidate123   
 SET NOCOUNT OFF;  
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

