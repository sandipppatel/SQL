CREATE PROCEDURE [Beta_usp_IU_ClientDoableAndDonts]  
 -- =============================================  
 -- Author  : HARESH KYADA  
 -- Create date : 09/12/2017  
 -- Description : Insert or update ClientDoableAndDonts for individual   
 /* Parameters : Exec [Beta_Usp_IU_ClientDoableAndDonts] 144, 236, 'test11', 2412, 1, 1  
   
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
 */  
 -- =============================================  
@ClientDoableAndDontsID INT = 0  
,@ClientID INT = 0  
,@Note VARCHAR(MAX) = ''  
,@CreatedBy INT = 0  
,@IsDoable BIT = 0  
,@CompanyID TINYINT=NULL  
  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
    
  IF (@ClientID <> ''   
   AND @ClientID IS NOT NULL   
   AND EXISTS (SELECT 1 FROM ClientMaster WITH(NOLOCK) WHERE ClientID = @ClientID))  
  BEGIN    
   IF (@ClientDoableAndDontsID = 0 OR NOT EXISTS (SELECT 1 FROM ClientDoableAndDonts WITH(NOLOCK) WHERE ClientDoableAndDontsID= @ClientDoableAndDontsID))  
    BEGIN  
     INSERT INTO [dbo].[ClientDoableAndDonts]  
         ([ClientID]  
         ,[Note]  
         ,[CreatedBy]  
         ,[CurrentDate]  
         ,[IsDoable]  
         ,CompanyID           
         )  
      VALUES  
         (@ClientID  
         ,@Note  
         ,@CreatedBy  
         ,GETDATE()  
         ,@IsDoable  
         ,@CompanyID           
         )  
     SET @ID = IDENT_CURRENT('ClientDoableAndDonts')  
    END  
   ELSE  
    BEGIN  
     
     UPDATE  [dbo].[ClientDoableAndDonts]  
      SET [ClientID] = @ClientID  
       ,[Note] = @Note  
       ,[CreatedBy] = @CreatedBy  
       ,[IsDoable] = @IsDoable  
       ,CompanyID=@CompanyID  
      WHERE ClientDoableAndDontsID = @ClientDoableAndDontsID        
              
     SET @ID = @ClientDoableAndDontsID  
    END     
  END  
 SELECT @ID  
  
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
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientDoableAndDonts';   
  
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    DECLARE @LinkID VARCHAR(36)=NULL  
  --    ,@ClientLinkID VARCHAR(36)=NULL;  
        
  --    SELECT @LinkID= LinkID FROM ClientDoableAndDonts WITH(NOLOCK) WHERE ClientDoableAndDontsID = @ID  
  
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE ClientDoableAndDonts SET LinkID=@LinkID WHERE ClientDoableAndDontsID = @ID  
  --     END  
      
  --    SELECT @ClientLinkID = LinkID FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID  
  
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientDoableAndDonts  
  --         @Note = ' + ISNULL('N''' + @Note + '''', 'NULL')+',  
  --         @IsDoable = ' + ISNULL(CAST(@IsDoable AS NVARCHAR(20)), 'NULL')+',             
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
  --END   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

