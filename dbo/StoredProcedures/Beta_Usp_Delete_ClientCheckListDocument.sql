CREATE PROCEDURE [Beta_Usp_Delete_ClientCheckListDocument]  
 -- =============================================  
 -- Author: Sweta  Rana  
 -- Create date : 8-4-2019  
 -- Description : Delete ClientCheckListDocument for individual   
 -- Parameters : EXEC [dbo].[Beta_Usp_Delete_ClientCheckListDocument] 33,1  
 -- =============================================  
 @CheckListAttachmentID INT = 0,  
 @CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT    
  Declare @LinkID VARCHAR(36)= NULL  
        SET @LinkID = (SELECT LinkID from CheckListAttachment WITH (NOLOCK) WHERE   CheckListAttachmentID=@CheckListAttachmentID)  
       print @LinkID  
      
  IF Exists(Select 1 FROM CheckListAttachment WITH (NOLOCK) WHERE CheckListAttachmentID = @CheckListAttachmentID)  
  BEGIN  
   DELETE FROM CheckListAttachment  
    WHERE CheckListAttachmentID = @CheckListAttachmentID  
    AND CompanyID=@CompanyID  
  END  
  SELECT @CheckListAttachmentID  
    
  ----------------------------  Client checks to  delete  in Linked Server   
   
   --BEGIN  
   -- DECLARE @IsLinked BIT  
   --  ,@LinkedServerName NVARCHAR(100)    
   --  ,@DatabaseName NVARCHAR(100)  
   --  ,@TalentChannelID INT = 0  
   --  ,@query NVARCHAR(MAX)=''  
       
  
   -- EXEC dbo.Usp_SC_LinkedServer_Existence    
   --  @TalentChannelID = @TalentChannelID,  
   --  @IsLinked = @IsLinked OUTPUT,    
   --  @LinkedServerName = @LinkedServerName OUTPUT,    
   --  @DatabaseName = @DatabaseName OUTPUT,    
   --  @StoredProcedureName = 'Beta_Usp_LinkedServer_Delete_ClientCheckListDocument';   
  
       
   -- IF(ISNULL(@IsLinked,0)=1)  
     
   --   SET @query =  'EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Beta_Usp_LinkedServer_Delete_ClientCheckListDocument  
   --                                        @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')   
  
   --       print @query  
   --   EXEC sp_executesql @query;  
   -- END   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0  
 END CATCH;  
END

GO

