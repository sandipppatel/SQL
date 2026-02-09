
  
CREATE PROCEDURE [Usp_SC_LinkedServer_Existence]  
      
    @TalentChannelID INT,  
    @IsLinked BIT OUTPUT,  
    @LinkedServerName NVARCHAR(100) OUTPUT,  
    @DatabaseName NVARCHAR(100) OUTPUT,  
    @StoredProcedureName NVARCHAR(150)=NULL  
AS  
BEGIN  
    DECLARE @LinkedServer NVARCHAR(100),  
            @Database NVARCHAR(100),  
            @IsLinkedServer BIT = 0,  
            @IsActive BIT = 0,  
            @Result INT = 0;  
  
    SELECT @LinkedServer = '3.85.182.226',  
           @Database = 'HealthWorks'      
  
	   SET @IsLinked = 0;  
       SET @LinkedServerName = @LinkedServer;  
       SET @DatabaseName = @Database;  
	   return
        IF EXISTS (SELECT 1 FROM sys.servers WHERE NAME = @LinkedServer AND is_linked = 1)  
   BEGIN  
    DECLARE @SqlQuery NVARCHAR(MAX) =  
    'IF EXISTS (SELECT 1 FROM ['  
    + @LinkedServer + '].[' + @Database  
    + '].sys.procedures WHERE name = @ProcName) SET @Result = 1 ELSE SET @Result = 0';  
  
   -- Execute the dynamic query using sp_executesql      
   IF(@StoredProcedureName IS NOT NULL)  
    BEGIN  
     EXEC sp_executesql  
      @SqlQuery,  
      N'@ProcName NVARCHAR(150), @Result INT OUTPUT',  
      @ProcName = @StoredProcedureName,  
      @Result = @Result OUTPUT;  
     IF(@Result=1)  
      BEGIN  
       SET @IsLinked = 1;  
       SET @LinkedServerName = @LinkedServer;  
       SET @DatabaseName = @Database;  
      END  
    END  
   ELSE  
    BEGIN  
     SET @IsLinked = 1;  
     SET @LinkedServerName = @LinkedServer;  
     SET @DatabaseName = @Database;  
    END  
   END  
  
END;

GO

