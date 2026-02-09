
CREATE PROCEDURE [Usp_SC_LinkedServer_JobSeeker_Get_JobRequirementDetails]  
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: 30 JAN 2024  
-- Description: Get Job Requirements  
@RequirementID INT = 0  
,@ClientID INT = 0  
,@LinkID VARCHAR(36) = NULL   
,@TalentChannelID INT=0  
AS  
     BEGIN  
         SET NOCOUNT ON;  
         BEGIN TRY    
    DECLARE @LinkedServerName VARCHAR(100)  
    ,@DatabaseName VARCHAR(100)  
    ,@IsLinkedServer BIT=0  
    ,@IsActive BIT=0  
    ,@IsLinked BIT=0  
   SELECT  @LinkedServerName=LinkedServerName  
			,@DatabaseName=DatabaseName  
			,@IsLinkedServer=IsLinkedServer  
			,@IsActive=IsActive  
   FROM LinkedServerMaster WITH(NOLOCK)  
   WHERE TalentChannelID=@TalentChannelID AND IsActive=1  
         
   DECLARE @StoredProcedureName VARCHAR(150)='Usp_SC_JobSeeker_Get_JobRequirementDetails'  
   DECLARE @query NVARCHAR(MAX);  
     
   If(@IsActive=1)  
    BEGIN  
	print 'hello'
     DECLARE @SqlQueryCan NVARCHAR(MAX)=''  
     DECLARE @CandidateID INT=0  
     SET @SqlQueryCan = '  
          SELECT @CandidateID=CandidateID  
          FROM [' + @LinkedServerName + '].['+@DatabaseName+'].dbo.CandidateMaster  
          WHERE LinkID = ''' + @LinkID + ''''  
		
     EXEC sp_executesql @SqlQueryCan, N'@CandidateID INT OUTPUT', @CandidateID OUTPUT 
	 IF(@CandidateID IS NULL)
		BEGIN
			SET @CandidateID=0
		END
     SET @query = '    
         EXEC ['+@LinkedServerName+'].'+@DatabaseName+'.dbo.'+ @StoredProcedureName  +'   
        @RequirementID = '+ CAST(@RequirementID AS NVARCHAR(20))+',    
        @ClientID = '+ CAST(@ClientID AS NVARCHAR(20))+',   
        @CandidateID = '+ CAST(@CandidateID AS NVARCHAR(20))+',    
        @TalentChannelID = '+ CAST(@TalentChannelID AS NVARCHAR(20))    
        print  @query;   
        EXEC sp_executesql @query;   
    END  
  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END

GO

