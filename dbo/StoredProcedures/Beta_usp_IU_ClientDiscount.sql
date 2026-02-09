CREATE PROCEDURE [Beta_usp_IU_ClientDiscount]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 09/12/2017  
 -- Description : Insert or update ClientDiscount for individual   
 /*Parameters : Exec [Usp_IU_ClientDiscount]   
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
*/  
 -- =============================================  
 @ClientDiscountID INT = 0  
 ,@DiscountTypeID INT = 0  
 ,@ClientID INT = 0  
 ,@DiscountPercentage NUMERIC(18, 4) = 0  
 ,@CreatedOrModifiedBy INT = 0   
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
    
  SET @DiscountPercentage =CASE WHEN ISNULL(@DiscountPercentage,0)>1 THEN   
    ISNULL(@DiscountPercentage,0)/100  
   ELSE   
    ISNULL(@DiscountPercentage,0)  
   END  
  IF (@DiscountTypeID <> 0 AND @DiscountTypeID IS NOT NULL AND @ClientID <> 0  
    AND @ClientID IS NOT NULL AND @DiscountPercentage IS NOT NULL      
    )  
  BEGIN  
   IF (@ClientDiscountID=0 OR NOT EXISTS ( SELECT 1  
      FROM ClientDiscount WITH (NOLOCK)  
      WHERE ClientDiscountID = @ClientDiscountID  
      )  
     )   
    BEGIN  
     IF @DiscountPercentage <> 0  
      BEGIN  
       INSERT INTO [dbo].ClientDiscount (  
        DiscountTypeID  
        ,ClientID  
        ,DiscountPercentage  
        ,CreatedBy  
        ,CreatedDate  
        ,CompanyID  
        )  
       VALUES (  
        @DiscountTypeID  
        ,@ClientID  
        ,@DiscountPercentage  
        ,@CreatedOrModifiedBy  
        ,GETDATE()  
        ,@CompanyID  
        )  
       SET @ID = IDENT_CURRENT('ClientDiscount')  
      END  
    END  
   ELSE  
    BEGIN  
     UPDATE [dbo].ClientDiscount  
     SET DiscountTypeID = @DiscountTypeID  
      ,ClientID = @ClientID  
      ,DiscountPercentage = @DiscountPercentage  
      ,ModifiedBy = @CreatedOrModifiedBy  
      ,ModifiedDate = GETDATE()  
      ,CompanyID=@CompanyID  
     WHERE ClientDiscountID = @ClientDiscountID  
        
     SET @ID = @ClientDiscountID  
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
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientDiscount';   
      
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    DECLARE @LinkID VARCHAR(36)=NULL  
  --    ,@ClientLinkID VARCHAR(36)=NULL  
  --    ,@DiscountTypeText VARCHAR(150)=NULL  
      
  --    SELECT @LinkID = LinkID FROM ClientDiscount WITH(NOLOCK) WHERE ClientDiscountID=@ID  
        
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE ClientDiscount SET LinkID = @LinkID  WHERE ClientDiscountID=@ID  
  --     END  
  
  --    SELECT @ClientLinkID = LinkID FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID  
  
  --    SELECT @DiscountTypeText=DiscountTypeText FROM DiscountTypeMaster WITH(NOLOCK) WHERE DiscountTypeID=@DiscountTypeID  
        
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientDiscount  
  --       @DiscountTypeText = ' + ISNULL('N''' + @DiscountTypeText + '''', 'NULL')+',  
  --       @DiscountPercentage = ' + ISNULL(CAST(@DiscountPercentage AS NVARCHAR(20)), 'NULL')+',  
  --       @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',  
  --       @ClientLinkID = ' + ISNULL('N''' + @ClientLinkID + '''', 'NULL')  
        
  --    PRINT @QUERY  
  
  --    BEGIN TRY  
  --     EXEC sp_executesql @query;  
  --    END TRY  
  --    BEGIN CATCH  
  --     EXEC dbo.Usperrorhandling  
  --    END CATCH;             
  --   END  
  -- END   
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

