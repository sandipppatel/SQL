
  
CREATE PROCEDURE[Usp_SC_I_UploadJob]  
-- =============================================  
-- Author:  Aravindhan. R  
-- Create date: 01-25-2022  
-- Description: Insert Jobs Via Manual job Upload.  
-- exec Usp_SC_I_UploadJob 'Rangam SourceConnect','Deveoper','Dot Net Core','Malvern,'PA USA','19355',1,  
-- =============================================  
-- IF @JobType = 'Contingent' set @Source = 'Contingent'  Condition removed by Aravindhan as per discussion with  
-- Sunil Patel & Pradeep Mohanta on 20-Jul-2022  
  
@ClientID INT=0,  
@ClientName     VARCHAR(250) = '',  
@JobTitle       VARCHAR(200) = '',  
@JobDescription VARCHAR(MAX) = '',  
@Location       VARCHAR(200) = '',  
@ZipCode       VARCHAR(200) = '',  
@Qualification VARCHAR(100) = '',  
@Experience    VARCHAR(20) = '',  
@JobType  VARCHAR(100) = '',  
@Source VARCHAR(25)='Upload',  
@CallFrom bit=0  
AS  
    BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
             
   DECLARE @JobScrapingCompanyID INT=0  
    
   IF EXISTS(SELECT 1 FROM ClientMaptoScrapingCompany WITH(NOLOCK) WHERE ClientID=@ClientID)  
   BEGIN      
    SELECT @JobScrapingCompanyID=JobScrapingCompanyID FROM ClientMaptoScrapingCompany WITH(NOLOCK) WHERE ClientID=@ClientID   
  
    IF NOT EXISTS( SELECT 1 FROM ClientMaptoScrapingCompany WITH(NOLOCK) WHERE ClientID=@ClientID)  
     BEGIN       
      INSERT INTO ClientMaptoScrapingCompany(ClientID,JobScrapingCompanyID)  
      VALUES(@ClientID,@JobScrapingCompanyID)  
     END  
   END  
  ELSE  
   BEGIN  
      
    IF NOT EXISTS(SELECT 1 FROM JobScrapingCompany WITH(NOLOCK) WHERE Company=@ClientName)  
    BEGIN  
     INSERT INTO JobScrapingCompany(Company,FileName,AuthToken,URL,FilePath,FileSize,DateUpdated,IsActive)  
     VALUES(@ClientName,'Manual',NULL,NULL,NULL,NULL,GETDATE(),1)  
  
     SET @JobScrapingCompanyID = IDENT_CURRENT('JobScrapingCompany')  
  
     INSERT INTO ClientMaptoScrapingCompany(ClientID,JobScrapingCompanyID)  
     VALUES(@ClientID,@JobScrapingCompanyID)  
    END  
    ELSE  
    BEGIN  
     SELECT @JobScrapingCompanyID = JobScrapingCompanyID FROM JobScrapingCompany WITH(NOLOCK) WHERE Company=@ClientName  
    IF NOT EXISTS(SELECT 1 FROM ClientMaptoScrapingCompany WITH(NOLOCK) WHERE JobScrapingCompanyID=@JobScrapingCompanyID)  
    BEGIN  
     INSERT INTO ClientMaptoScrapingCompany(ClientID,JobScrapingCompanyID)  
      VALUES(@ClientID,@JobScrapingCompanyID)  
    END;  
       
    END  
  
      
  END      
  DECLARE @ID INT = 0;                       
                INSERT INTO [dbo].[JobCollection]  
                (   
     [Client],      
     [JobTitle],   
     [Source],     
     [JobDescription],  
     [Location],  
     [ZipCode],  
     [IsActive],  
     [CreatedDate],  
     [JobScrapingCompanyID]                           
                )  
                VALUES  
                (  
     RTRIM(LTRIM(@ClientName)),  
     RTRIM(LTRIM(@JobTitle)),  
     @Source,  
     RTRIM(LTRIM(@JobDescription)),  
     RTRIM(LTRIM(@Location)),  
     @ZipCode,  
     1,  
     GETDATE(),  
     @JobScrapingCompanyID                 
                );  
    SET @ID = IDENT_CURRENT('JobCollection')   
    IF @CallFrom=0  
     BEGIN  
      INSERT INTO [dbo].[JobCollectionExtension](  
       JobCollectionID,  
       Qualification,  
       Experience,  
       JobType,  
       UploadType)      
        VALUES(   
       @ID,  
       @Qualification,  
       @Experience,  
       @JobType,  
       2 ) ;-- Upload Manual Job Type    
     END   
     SELECT @ID;  
        SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  SELECT 0;  
   EXEC dbo.Usperrorhandling;               
    END CATCH;  
    END;

GO

