CREATE PROCEDURE [dbo].[Usp_Service_Get_EmailNotificationToUser]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 14-mar-16  
 -- Description : Get EmailNotificationToUser for individual   
 --Parameters : Exec [Usp_Service_Get_EmailNotificationToUser] @EmailNotificationToUserID = 631771 
 --             Exec [Usp_Service_Get_EmailNotificationToUser] @EmailNotificationToUserID = 631766
 --             Exec [Usp_Service_Get_EmailNotificationToUser] @EmailNotificationToUserID = 631747
 
 -- =============================================  
 @EmailNotificationToUserID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  ;WITH AA as (
  SELECT   
   EmailNotificationToUserID  
   ,EmailTo  
   ,EmailSubject  
   ,EmailBody  
   ,CASE WHEN (ENU.SenderUserID = 0 OR ENU.SenderUserID is null ) THEN 55 else ENU.SenderUserID end  SenderUserID  
   ,EmailCC  
   ,EmailBCC  
   ,UserName=FEM.UserName  
   ,UserEmail=FEM.Email  
   ,FEM.Password  
   ,NULL ServerName  
   ,NULL Port  
   ,NULL IsSSLRequired  
   , CASE WHEN fem.FromEmailID is not null THEN fem.FromEmailID
        ELSE 
            CASE WHEN ENU.CompanyID = 1  then 1
                WHEN  ENU.CompanyID = 14 then 551 END 
        END    FromEmailID  
   ,DisplayName=case when fem.ClientAccountTypeID=2 then 'Talon' else   
     'Rangam Consultants Inc.' end    
                  ,fem.IsActive  
  FROM EmailNotificationToUser ENU WITH (NOLOCK)  
   Left  join FromEmailMaster fem WITH (NOLOCK)   
    on fem.FromEmailID = ISNULL(ENU.FromEmailID ,1)
 WHERE ENU.EmailNotificationToUserID = @EmailNotificationToUserID 
			AND EmailTo IS NOT NULL
			AND EmailBody IS NOT NULL
			AND EmailSubject IS NOT NULL
  ) 
   SELECT   
   EmailNotificationToUserID  
   ,EmailTo  
   ,EmailSubject  
   ,EmailBody  
   ,SenderUserID  
   ,EmailCC  
   ,EmailBCC  
   ,UserName=FEM.UserName  
   ,UserEmail=FEM.Email 
   ,FEM.Password  
   ,CSM.ServerName  
   ,CSM.Port  
   ,CSM.IsSSLRequired  
   ,AA.FromEmailID  
   ,DisplayName  
   ,AA.IsActive 
 FROM AA
    Left  join FromEmailMaster fem WITH (NOLOCK)   
        on fem.FromEmailID = aa.FromEmailID 
    Left Join CompanyServerMaster CSM WITH(NOLOCK)   
        ON CSM.CompanyServerID = FEM.CompanyServerID

    
  
   SELECT AttachmentName  
     ,AttachedDocument  
     ,DocumentExtension  
     ,DocumentType  
     ,CreatedModifiedDate  
     ,CompanyID   
   FROM EmailToNotificationAttachment WITH(NOLOCK)  
   WHERE EmailNotificationToUserID = @EmailNotificationToUserID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

