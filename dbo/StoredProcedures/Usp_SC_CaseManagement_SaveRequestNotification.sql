CREATE PROCEDURE [Usp_SC_CaseManagement_SaveRequestNotification]    
/*    
Author  :Sandip Patel     
Created ON. :     
Description :     
*/    
 @RequestID int,    
 @CreatedByID int,    
 @AssignedTo nvarchar(MAX)=null,    
 @OwnerID int=null,    
 @CC nvarchar(MAX)=null,    
 @DueDate datetime=null,    
 @CandidateID int=null,    
 @SatusID int=null,    
 @Status nvarchar(100)=null,    
 @PriorityID int=null,    
 @Priority nvarchar(100)=null,    
 @AccceptedBy int=null,    
 @RejectedBy int=null,    
 @ForwardedBy int=null,    
 @Type nvarchar(50)=null,    
 @ForwardedReason nvarchar(MAX)=null,    
 @ForwardedTo nvarchar(MAX)=null,    
 @ForwardedCC nvarchar(MAX)=null,    
 @RejectedReason nvarchar(MAX)=null,    
 @ClientName VARCHAR(500)=NULL,    
 @SubType VARCHAR(20)=NULL    
AS    
BEGIN    
 BEGIN TRAN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  DECLARE @ID INT=0    
  DECLARE @ClientID INT    
  SELECT @ClientID = [CaseManagementMasterList].ClientID     
   FROM [CaseManagementRequest] WITH(NOLOCK)    
   INNER JOIN [CaseManagementMasterList] WITH(NOLOCK) ON [CaseManagementRequest].EntityID = [CaseManagementMasterList].MasterListID    
   WHERE [CaseManagementRequest].RequestID = @RequestID    
    
  INSERT INTO [CaseManagementRequestNotification]    
    (RequestID, ClientID, CreatedByID, AssignedTo, OwnerID, CC, DueDate, CandidateID, SatusID, Status, PriorityID, Priority, AccceptedBy, RejectedBy, ForwardedBy, [Type], ForwardedReason, ForwardedTo, ForwardedCC, RejectedReason)    
   VALUES    
    (@RequestID, @ClientID, @CreatedByID, @AssignedTo, @OwnerID, @CC, @DueDate, @CandidateID, @SatusID, @Status, @PriorityID, @Priority, @AccceptedBy, @RejectedBy, @ForwardedBy, @Type, @ForwardedReason, @ForwardedTo, @ForwardedCC, @RejectedReason)    
     COMMIT TRAN    
  SELECT  @ID=@@IDENTITY     
      
  declare @tbl as table(ID int)    
      
      
  IF(@ID>0)    
   BEGIN    
    DECLARE @RequestType VARCHAR(500)=NULL    
    ,@RequestName VARCHAR(500)    
    ,@StatusText VARCHAR(500)    
    ,@PriorityText VARCHAR(500)    
    ,@OwnerShipID INT=0     
    ,@Notes VARCHAR(MAX)    
    ,@emailCC VARCHAR(2000)    
    ,@FirstName VARCHAR(50)    
    ,@LastName VARCHAR(50)    
    ,@Email VARCHAR(255)    
    ,@PreferredCommunication VARCHAR(500)    
    ,@DueDateS VARCHAR(50)    
    ,@TicketFor VARCHAR(150)    
    ,@UpdatedOn DATETIME    
   IF(@ClientID = 4)    
   BEGIN    
    select @RequestID=rn.requestID    
    ,@OwnerShipID=RR.OwnerShipID    
    ,@StatusText=ML.Value     
    ,@RequestName=RT.Name    
    ,@PriorityText=priors.Value     
    ,@RequestType=ent.Value    
    ,@AssignedTo=RN.AssignedTo    
    ,@emailCC=RN.CC    
    ,@Notes=STUFF(    
        (    
        SELECT ','+CONVERT( VARCHAR(max), RNotes.Note)    
        from CaseManagementRequestNote RNotes WITH(NOLOCK) where RNotes.RequestID=Rr.requestID    
        FOR XML PATH('')    
        ), 1, 1, '')    
     from CaseManagementrequestNotification rn with(nolock)    
    inner join CaseManagementrequest rr with(nolock)    
     on rr.requestID=rn.requestID    
    inner join CaseManagementRequestType RT WITH(NOLOCK)    
     ON RT.RequestTypeID=rr.RequestTypeID    
    inner join CaseManagementMasterList ML WITH(NOLOCK)    
     ON ML.MasterListID=rr.StatusID     
    inner join CaseManagementMasterList priors WITH(NOLOCK)    
     ON priors.MasterListID=rr.PriorityID    
    inner join CaseManagementMasterList ent WITH(NOLOCK)    
     ON ent.MasterListID=RR.EntityID    
    inner join CaseManagementEntityDatabaseSetup EDP WITH(NOLOCK)    
     ON EDP.EntityID=rr.EntityID    
    left join CaseManagementRequestNote NT WITH(NOLOCK) On NT.RequestID=RN.RequestID    
    where RT.ClientID=4 AND RN.RequestNotificationID=@ID    
    IF(@RequestID>0 )    
     BEGIN    
      INSERT INTO @tbl(ID)    
      EXEC TalentArbor.dbo.Beta_usp_Case_Open_Notification_To_User @RequestID    
      ,@OwnerShipID    
      ,@StatusText    
      ,@RequestName    
      ,@PriorityText    
      ,@RequestType    
      ,@AssignedTo    
      ,@Notes    
      ,@emailCC    
    
      SELECT CSM.ServerName    
       ,CSM.Port    
       ,CSM.IsSSLRequired    
       ,CSM.IsSMTPOrPOP3    
       ,FM.Email           
       ,FM.UserName    
       ,FM.Password    
       --,NT.EmailTo    
       ,EmailTo='nish@rangam.com;pradeepmohanta@rangam.com;haresh@rangam.com;suchitkhunt@rangam.com'    
       ,NT.EmailCC    
       ,NT.EmailBCC    
       ,NT.EmailSubject    
       ,Nt.EmailBody    
       ,IsModernAuth=CAST(1 as BIT)    
           
      FROM TalentArbor.dbo.emailnotificationtouser NT WITH(NOLOCK)    
       INNER JOIN TalentArbor.dbo.FromEmailMaster FM WITH(NOLOCK)    
        ON FM.FromEmailID=NT.FromEmailID    
       INNER JOIN TalentArbor.dbo.CompanyServerMaster CSM WITH(NOLOCK)    
        ON CSM.CompanyServerID=FM.CompanyServerID    
       WHERE EmailNotificationToUserID IN(select ID FROM @tbl)    
     END    
    END    
   ELSE IF(@ClientID = 2)    
    BEGIN    
     select @RequestID=rn.requestID    
      ,@OwnerShipID=RR.OwnerShipID    
      ,@StatusText=ML.Value     
      ,@RequestName=RT.Name    
      ,@PriorityText=priors.Value     
      ,@RequestType=ent.Value    
      ,@AssignedTo=RN.AssignedTo    
      ,@emailCC=RN.CC    
      ,@Notes=STUFF(    
         (    
         SELECT ','+CONVERT( VARCHAR(max), RNotes.Note)    
         from CaseManagementRequestNote RNotes WITH(NOLOCK) where RNotes.RequestID=Rr.requestID    
         FOR XML PATH('')    
         ), 1, 1, '')    
         
      ,@FirstName=ISNULL(Detail.FirstName,'')    
      ,@LastName=ISNULL(Detail.LastName,'')    
      ,@Email=ISNULL(Detail.Email,'')    
      ,@PreferredCommunication=ISNULL(Detail.PreferredCommunication,'')    
      ,@DueDateS=ISNULL(FORMAT (RR.DueDate, 'dd MMMM,yyyy'),'')    
      ,@TicketFor=ISNULL(ent.Value,'')    
      ,@UpdatedOn=RR.UpdatedOn    
    from CaseManagementrequestNotification rn with(nolock)    
    inner join CaseManagementrequest rr with(nolock)    
     on rr.requestID=rn.requestID    
    LEFT JOIN ( select RequestID=MAX(RequestID),    
     MAX(CASE WHEN dd.label = 'First Name' then aa.value end) Firstname,    
     MAX(CASE WHEN dd.label = 'Last Name' then aa.value end) LastName,    
     MAX(CASE WHEN dd.label = 'Email' then aa.value end) Email,    
     MAX(CASE WHEN dd.label = 'What is the best way to contact you?' then aa.value end) PreferredCommunication    
    FROM CaseManagementRequestDetail aa    
    INNER JOIN CaseManagementRequestTypeControl  dd    
     ON dd.RequestTypeControlID=aa.[Key]    
    Group By requestID    
    )Detail ON Detail.RequestID=RR.RequestID    
    inner join CaseManagementRequestType RT WITH(NOLOCK)    
     ON RT.RequestTypeID=rr.RequestTypeID    
    inner join CaseManagementMasterList ML WITH(NOLOCK)    
     ON ML.MasterListID=rr.StatusID     
    inner join CaseManagementMasterList priors WITH(NOLOCK)    
     ON priors.MasterListID=rr.PriorityID    
    inner join CaseManagementMasterList ent WITH(NOLOCK)    
     ON ent.MasterListID=RR.EntityID    
    inner join CaseManagementEntityDatabaseSetup EDP WITH(NOLOCK)    
     ON EDP.EntityID=rr.EntityID    
    left join RCaseManagementequestNote NT WITH(NOLOCK) On NT.RequestID=RN.RequestID    
    where RT.ClientID=2 AND RN.RequestNotificationID=@ID    
    IF(@RequestID>0 )    
     BEGIN    
      DECLARE @ContactUsUrl VARCHAR(500)=''    
      DECLARE @Code VARCHAR(10)=''    
      DECLARE @SubTypeCode VARCHAR(50)=''    
      SELECT @Code=SubCode FROM CaseManagementMasterList ML WITH(NOLOCK)      
        INNER JOIN  CaseManagementRequest RR WITH(NOLOCK)    
         ON ML.MasterListID=RR.EntityID    
        WHERE RequestID=@RequestID    
      IF(@Code='010001')    
       BEGIN             
        SELECT @ContactUsUrl='https://sandbox.TalentArbor.net/pfizer/contact'    
       END    
          
      IF(@SubType='Auto')    
       BEGIN    
        SET @SubTypeCode='Auto'    
       END    
      ELSE IF(@SubType='Portal' AND @Type='Created')    
       BEGIN    
        SET @SubTypeCode='Portal'    
       END    
      ELSE IF(@SubType='Portal' AND @Status='Close')    
       BEGIN    
        SET @SubTypeCode='RequesterClose'    
        SET @emailCC=NULL    
       END    
      ELSE    
       BEGIN    
        SET @SubTypeCode=NULL    
       END    
          
      INSERT INTO @tbl(ID)    
      EXEC TalentArbor.dbo.usp_Case_Open_Notification_To_User @RequestID    
      ,@OwnerShipID    
      ,@StatusText    
      ,@RequestName    
      ,@PriorityText    
      ,@RequestType    
      ,@AssignedTo    
      ,@Notes    
      ,@emailCC    
      ,@ClientName    
      ,@FirstName    
      ,@LastName    
      ,@Email    
      ,@PreferredCommunication    
      ,@DueDateS    
      ,@TicketFor    
      ,@ContactUsUrl    
      ,@SubTypeCode    
      ,@UpdatedOn    
    
      IF(@SubType='Auto')    
       BEGIN    
        SET @Type='Created'    
       END    
      ELSE IF(@SubType='Portal' AND @Status='Close')    
       BEGIN    
        SET @Type='RangamClose'    
       END    
          
      INSERT INTO @tbl(ID)    
      EXEC TalentArbor.dbo.usp_Case_Open_Notification_To_User @RequestID    
      ,@OwnerShipID    
      ,@StatusText    
      ,@RequestName    
      ,@PriorityText    
      ,@RequestType    
      ,@AssignedTo    
      ,@Notes    
      ,@emailCC    
      ,@ClientName    
      ,@FirstName    
      ,@LastName    
      ,@Email    
      ,@PreferredCommunication    
      ,@DueDateS    
      ,@TicketFor    
      ,@ContactUsUrl    
      ,@Type    
      ,@UpdatedOn    
    
      SELECT CSM.ServerName    
       ,CSM.Port    
       ,CSM.IsSSLRequired    
       ,CSM.IsSMTPOrPOP3    
       ,FM.Email           
       ,FM.UserName    
       ,FM.Password    
       --,NT.EmailTo    
       ,EmailTo='pradeepmohanta@rangam.com;haresh@rangam.com;suchitkhunt@rangam.com;sivaranjany@rangam.com'    
       ,NT.EmailCC    
       ,NT.EmailBCC    
       ,NT.EmailSubject    
       ,Nt.EmailBody    
       ,IsModernAuth=CAST(0 as BIT)    
       ,@ClientName as ClientName    
           
      FROM TalentArbor.dbo.emailnotificationtouser NT WITH(NOLOCK)    
       INNER JOIN TalentArbor.dbo.FromEmailMaster FM WITH(NOLOCK)    
        ON FM.FromEmailID=NT.FromEmailID    
       INNER JOIN TalentArbor.dbo.CompanyServerMaster CSM WITH(NOLOCK)    
        ON CSM.CompanyServerID=FM.CompanyServerID    
       WHERE EmailNotificationToUserID IN(select ID FROM @tbl)    
    
     END    
    END    
  END    
 END TRY    
    BEGIN CATCH    
  ROLLBACK TRAN    
  EXEC uspErrorHandling  
 END CATCH    
END

GO

