CREATE PROCEDURE [Usp_Job_ArchiveRchilliDetailsMaster]  
/*  
Author  : SANDIP PATEL  
Created ON. : 01-Nov-2019  
Description : RChilli json moved to archive database.  
Parameter : EXEC  [dbo].[Usp_Job_ArchiveRchilliDetailsMaster]  
*/  
  
AS  
     BEGIN  
         BEGIN TRY  
                
   DECLARE @Start INT  
   DECLARE @End INT  
   DECLARE @Inc  INT, @max int, @min int   
  
   Select @Start = min([RchilliDetailsMasterID]), @max = MAX([RchilliDetailsMasterID])   
     FROM TalentArbor.dbo.[RchilliDetailsMaster] WITH(NOLOCK) WHERE DATEADD(day,-30,GETDATE()) > CreatedDate and [RchilliJsonData] IS NOT NULL  
   SET @min = @Start   
   SET @Inc =20000;  
   SET @End = @Start + @Inc;  
   
  
   WHILE @min <= @max  
   BEGIN  
    
      INSERT INTO [ArchiveDBData].TalentArbor.[RchilliDetailsMaster]  
       ([RchilliDetailsMasterID],[RchilliJsonData])  
      SElect    
       [RchilliDetailsMasterID],[RchilliJsonData]  
      FROM TalentArbor.dbo.[RchilliDetailsMaster] RC WITH (NOLOCK)  
       Where [RchilliDetailsMasterID] between @Start and @End  and [RchilliJsonData] IS NOT NULL  
     
      UPDATE TalentArbor.dbo.[RchilliDetailsMaster] SET  [RchilliJsonData] = NULL  
       Where [RchilliDetailsMasterID] between @Start and @End  
  
     --Select  @Start, @End, @min, @Max  
  
     SET @Start = @End + 1;  
     SET @End = @End + @Inc;  
   
    SET @min = @Start  
   
   END    
  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

