CREATE PROCEDURE [Beta_usp_IU_ResumeEducation]  
-- =============================================  
-- Author :HARESH KYADA   
-- Create date : 09/13/2017  
-- Description : Insert/update ResumeEducation  
-- =============================================  
 -- Add the parameters for the stored procedure here    
    @DegreeName VARCHAR(255)=NULL  
   ,@InstitutionName VARCHAR(255)=NULL  
   ,@EducationDetails VARCHAR(max)=NULL  
   ,@PassingYear INT=NULL  
   ,@ResumeID INT=0  
   ,@IsGraduate BIT=0  
   ,@Major VARCHAR(50)=NULL  
   ,@Minor VARCHAR(50)=NULL  
   ,@Address1 VARCHAR(200)=NULL  
   ,@Address2  VARCHAR(200)=NULL  
   ,@ZIPCode VARCHAR(20)=NULL  
   ,@AddressID INT =null     
   ,@CompanyID TINYINT=NULL  
   ,@IsUpdatefromBackground BIT=0  
   ,@ZIPCodeID INT = 0
AS  
BEGIN  
 BEGIN TRY  
 -- SET NOCOUNT ON added to prevent extra result sets from  
   
 SET NOCOUNT ON;  
    
 IF((@ZIPCodeID IS NULL OR @ZIPCodeID = 0) AND @ZIPCode IS NOT NULL AND @ZIPCode<>'')  
  BEGIN  
   SELECT @ZIPCodeID=ZIPCodeID FROM  ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@ZIPCode  
  END    
 IF(@ResumeID<>0)  
  BEGIN  
   IF(((@DegreeName IS NOT NULL AND @DegreeName!='')  
    OR (@EducationDetails IS NOT NULL AND @EducationDetails!='')      
     )  
    AND NOT EXISTS(SELECT 1 FROM [ResumeEducation] WITH(NOLOCK) WHERE ResumeID = @ResumeID))  
   --insert        
    BEGIN  
     INSERT INTO [dbo].[ResumeEducation]  
      (   
      DegreeName  
      ,InstitutionName  
      ,EducationDetails  
      ,PassingYear  
      ,IsGraduate  
      ,Major  
      ,Minor  
      ,ResumeID  
      ,Address1  
      ,ZIPCodeID  
      ,CompanyID   
      )    
     VALUES   
      (              
      @DegreeName  
      ,@InstitutionName  
      ,@EducationDetails  
      ,@PassingYear  
      ,@IsGraduate  
      ,@Major  
      ,@Minor  
      ,@ResumeID  
      ,@Address1  
      ,@ZIPCodeID  
      ,@CompanyID   
      )   
    END  
   --update  
   ELSE  
    BEGIN   
        IF @IsUpdatefromBackground =  0   
        BEGIN  
         UPDATE  [dbo].[ResumeEducation]   
          SET DegreeName=@DegreeName  
           ,InstitutionName=@InstitutionName  
           ,EducationDetails=@EducationDetails  
           ,PassingYear=@PassingYear  
          WHERE ResumeID = @ResumeID     
          END  
      ELSE   
        BEGIN  
        UPDATE  [dbo].[ResumeEducation]   
          SET DegreeName=@DegreeName  
           ,InstitutionName=@InstitutionName  
           ,EducationDetails=@EducationDetails  
           ,PassingYear=@PassingYear  
           ,IsGraduate=@IsGraduate  
           ,Major=@Major  
           ,Minor=@Minor  
           ,Address1=@Address1  
           ,ZIPCodeID=@ZIPCodeID  
          WHERE ResumeID = @ResumeID   
  
        END  
    END  
  END  
 END TRY         
 BEGIN CATCH  
   EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

