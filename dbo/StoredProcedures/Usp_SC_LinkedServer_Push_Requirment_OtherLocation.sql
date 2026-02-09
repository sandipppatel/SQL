
CREATE PROCEDURE [Usp_SC_LinkedServer_Push_Requirment_OtherLocation]  
-- =============================================  
-- Author :HARESH KYADA   
-- Create date : 12 FEB  2024  
-- Description: push Other Location   
-- EXEC Usp_SC_LinkedServer_Push_Requirment_OtherLocation 47341  
 @RequirementOtherLocationID INT =0  
   
AS  
BEGIN  
 BEGIN TRY  
     
  DECLARE @LinkID VARCHAR(36)=NULL  
   ,@LinkRequirementID VARCHAR(36)=NULL  
   ,@OtherAddress VARCHAR(200)=NULL  
   ,@OtherZIPCode NVARCHAR(15) = NULL  
   ,@OtherZIPCodeID INT = NULL  
   ,@Status VARCHAR(150) =NULL   
   ,@ActualWorkOrderCode varchar(150) = NULL  
   ,@OtherLocationComment varchar(500)= NULL  
   ,@RequirementID INT=0  
  
   IF(@RequirementOtherLocationID>0)  
    BEGIN  
     SELECT @LinkID=LinkID,@RequirementID=RequirementID FROM RequirementOtherLocation WITH(NOLOCK) WHERE RequirementOtherLocationID=@RequirementOtherLocationID  
     IF(@LinkID IS NULL)  
      BEGIN  
       SET @LinkID=NEWID();  
       UPDATE RequirementOtherLocation SET LinkID=@LinkID WHERE RequirementOtherLocationID=@RequirementOtherLocationID  
      END  
        
      SELECT @LinkRequirementID=LinkID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementID=@RequirementID  
       
        
      select top 1 @OtherAddress=AD.Address1  
      ,@OtherZIPCode=AD.ZIPCode  
      ,@OtherZIPCodeID =AD.ZIPCodeID  
      ,@Status=stxn.StatusName   
      ,@ActualWorkOrderCode=RM.ActualWorkOrderCode  
      ,@OtherLocationComment=RM.OtherLocationComment       
     FROM RequirementOtherLocation RM WITH(NOLOCK)   
     LEFT JOIN vw_SC_AddressDetail AD   
      ON AD.AddressID=RM.AddressID  
     LEFT JOIN StatusMaster stxn WITH (NOLOCK)   
      ON RM.StatusID = stxn.StatusID  
       
     WHERE RM.RequirementOtherLocationID=@RequirementOtherLocationID;  
       
      
      --DECLARE @IsLinked BIT,    
      -- @LinkedServerName NVARCHAR(100),    
      -- @DatabaseName NVARCHAR(100),    
      -- @TalentChannelID INT = 0  
      -- ,@query NVARCHAR(MAX)=''  
  
      --   EXEC dbo.Usp_SC_LinkedServer_Existence    
      --   @TalentChannelID = @TalentChannelID,  
      --   @IsLinked = @IsLinked OUTPUT,    
      --   @LinkedServerName = @LinkedServerName OUTPUT,    
      --   @DatabaseName = @DatabaseName OUTPUT,    
      --   @StoredProcedureName = 'Usp_SC_LinkedServer_Pull_Requirement_OtherLocation';   
  
      -- IF (@IsLinked = 1)  
      --  BEGIN   
           
      --    SET @query = '    
      --      EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Usp_SC_LinkedServer_Pull_Requirement_OtherLocation     
      --     @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',  
      --     @OtherAddress = ' + ISNULL('N''' + @OtherAddress + '''', 'NULL')+',  
      --     @OtherZIPCode = ' + ISNULL('N''' + @OtherZIPCode + '''', 'NULL')+',  
      --     @OtherZIPCodeID = ' + ISNULL('N''' + CAST(@OtherZIPCodeID AS VARCHAR(20)) + '''', 'NULL')+',  
      --     @Status = ' + ISNULL('N''' + @Status + '''', 'NULL')+',  
      --     @ActualWorkOrderCode = ' + ISNULL('N''' + @ActualWorkOrderCode + '''', 'NULL')+',  
      --     @OtherLocationComment = ' + ISNULL('N''' + @OtherLocationComment + '''', 'NULL')+',  
      --     @LinkRequirementID = ' + ISNULL('N''' + CAST(@LinkRequirementID AS VARCHAR(20)) + '''', 'NULL')  
            
      --    Print @query    
         
      --    EXEC sp_executesql @query;            
            
      --  END  
        
    END  
 END TRY         
 BEGIN CATCH  
   EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

