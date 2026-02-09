CREATE PROCEDURE [Beta_usp_IU_ClientPartner]  
-- =============================================  
--Author  : HARESH KYADA  
--Created On : 09/12/2017  
--Description : [Usp_IU_ClientPartner]  
--Parameters : exec Usp_IU_ClientPartner    
  
-- Hrishikesh Nangare  
-- Update :  Added  Linked server script   
-- Date : 16/02/2024  
-- =============================================  
 @ClientPartnerID INT =0  
 ,@ClientID INT =0  
 ,@FirstName VARCHAR(100) = NULL  
 ,@LastName VARCHAR(50) = NULL  
 ,@Email VARCHAR(255) = ''  
 ,@PhoneNumber VARCHAR(12) = NULL  
 ,@IsActive BIT = 1  
 ,@IsVMSIncluded BIT = 0  
 ,@IsHiringMgrIncluded BIT = 0  
 ,@CreatedORModifiedBy INT = 0  
 ,@ServiceFee NUMERIC(9,2) = 0.00  
 ,@ServiceFeeType TINYINT = NULL  
 ,@OrganizationName varchar(100) = ''  
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
      
  IF(NOT EXISTS  
           (  
               SELECT 1  
               FROM dbo.ClientPartner WITH(NOLOCK)  
               WHERE ClientPartnerID = @ClientPartnerID  
           ))  
     BEGIN  
   INSERT INTO [dbo].ClientPartner  
    (  
     ClientID  
     ,FirstName  
     ,LastName  
     ,PhoneNumber  
     ,Email  
     ,IsActive   
     ,IsVMSIncluded   
     ,IsHiringMgrIncluded  
     ,CreatedBy  
     ,CreatedDate  
     ,ServiceFee  
     ,ServiceFeeType  
     ,OrganizationName  
     ,CompanyID  
    )  
   VALUES  
    (  
     @ClientID  
     ,@FirstName  
     ,@LastName  
     ,@PhoneNumber  
     ,@Email  
     ,@IsActive  
     ,@IsVMSIncluded  
     ,@IsHiringMgrIncluded  
     ,@CreatedORModifiedBy  
     ,GETDATE()  
     ,@ServiceFee  
     ,@ServiceFeeType  
     ,@OrganizationName  
     ,@CompanyID  
    )     
       
    SET @ID=IDENT_CURRENT('ClientPartner')         
   END   
  ELSE  
   BEGIN  
    UPDATE [dbo].ClientPartner SET   
      ClientID = @ClientID  
      ,FirstName = @FirstName  
      ,LastName = @LastName  
      ,PhoneNumber = @PhoneNumber  
      ,Email = @Email  
      ,IsActive = @IsActive  
      ,IsVMSIncluded = @IsVMSIncluded  
      ,IsHiringMgrIncluded = @IsHiringMgrIncluded  
      ,ModifiedBy = @CreatedORModifiedBy  
      ,ModifiedDate = GETDATE()   
      ,ServiceFee = @ServiceFee  
      ,ServiceFeeType = @ServiceFeeType  
      ,OrganizationName = @OrganizationName  
      ,CompanyID=@CompanyID  
     WHERE ClientPartnerID=@ClientPartnerID  
  
      
    SET @ID = @ClientPartnerID  
   END     
  
  Select @ID  
  SET NOCOUNT OFF;  
  
  --======================================================================================  
  -- Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  
  --IF(@ID>0)  
  -- BEGIN  
  --  DECLARE @IsLinked BIT  
  --   ,@LinkedServerName NVARCHAR(100)    
  --   ,@DatabaseName NVARCHAR(100)  
  --   ,@TalentChannelID INT = 0  
  --   ,@query NVARCHAR(MAX)=''       
   
  --  EXEC dbo.Usp_SC_LinkedServer_Existence    
  --   @TalentChannelID = @TalentChannelID,  
  --   @IsLinked = @IsLinked OUTPUT,    
  --   @LinkedServerName = @LinkedServerName OUTPUT,    
  --   @DatabaseName = @DatabaseName OUTPUT,    
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientPartner';   
  
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    Declare @LinkID VARCHAR(36)=NULL  
  --    ,@ClientLinkID VARCHAR(36)=NULL;  
        
  --    SELECT @LinkID=LinkID from ClientPartner WITH(NOLOCK) WHERE ClientPartnerID=@ID  
        
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE ClientPartner SET LinkID=@LinkID WHERE ClientPartnerID=@ID  
  --     END  
  
  --    SELECT @ClientLinkID = LinkID FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID  
  
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientPartner  
  --         @FirstName = ' + ISNULL('N''' + @FirstName + '''', 'NULL')+',  
  --         @LastName = ' + ISNULL('N''' + @LastName + '''', 'NULL')+',  
  --         @Email = ' + ISNULL('N''' + @Email + '''', 'NULL')+',  
  --         @PhoneNumber = ' + ISNULL('N''' + @PhoneNumber + '''', 'NULL')+',  
  --         @IsActive = ' + ISNULL(CAST(@IsActive AS NVARCHAR(20)), 'NULL')+',  
  --         @IsVMSIncluded = ' + ISNULL(CAST(@IsVMSIncluded AS NVARCHAR(20)), 'NULL')+',  
  --         @IsHiringMgrIncluded = ' + ISNULL(CAST(@IsHiringMgrIncluded AS NVARCHAR(20)), 'NULL')+',  
  --         @ServiceFee = ' + ISNULL(CAST(@ServiceFee AS NVARCHAR(20)), 'NULL')+',  
  --         @ServiceFeeType = ' + ISNULL(CAST(@ServiceFeeType AS NVARCHAR(20)), 'NULL')+',  
  --         @OrganizationName = ' + ISNULL('N''' + @OrganizationName + '''', 'NULL')+',             
  --         @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',  
  --         @ClientLinkID = ' + ISNULL('N''' + @ClientLinkID + '''', 'NULL')  
             
                 
  --    print @query  
            
  --    BEGIN TRY  
  --     EXEC sp_executesql @query;  
  --    END TRY  
  --    BEGIN CATCH  
  --     EXEC dbo.Usperrorhandling  
  --    END CATCH;  
  --  END   
  -- END  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

