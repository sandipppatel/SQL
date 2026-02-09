

CREATE PROCEDURE [dbo].[Usp_AI_IU_CandidateSkills_V2]  
 -- =============================================  
 -- Author      : Sunil Jadhav.  
 -- Create date : 21-01-2025  
 -- Description : Candidate Skills store in Table.  
 -- Parameters  : Exec [dbo].[Usp_AI_IU_CandidateSkills_V2] 
 --Change History   
 --Sr.No   Name            Date              Reason                  Change  
 -- =============================================  
  @CandidateID INT = 0  
 ,@Skills CandidateSkillsType READONLY  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
   DECLARE @count INT =0,  
           @Counter INT =0,  
           @SkillDetailID INT =0,  
         @PriorityLevel INT  =0,  
         @UserID INT         = 2602  ,
		 @SkillsID INT =0,
		 @ResumeID INT =(Select ResumeID From CandidateResume  WITH (NOLOCK) WHERE CandidateID =@CandidateID  )
		,@CompanyID INT =(SELECT CompanyID from CandidateMAster WITH (NOLOCK) WHERE CandidateID =@CandidateID  )
  
IF (SELECT Count(1) FROM @Skills)>0  
 BEGIN  
   SELECT @SkillsID= SkillsID FROM ResumeSkills WITH (NOLOCK) WHERE ResumeID=@ResumeID  
     IF(@SkillsID=0 or @SkillsID IS NULL )  
      BEGIN  
       INSERT INTO [dbo].[ResumeSkills](ResumeID,CompanyID )    
        VALUES (@ResumeID,@CompanyID )   
       SET  @SkillsID=IDENT_CURRENT('ResumeSkills')         
      END  
  
     IF Exists (Select 1 from @Skills  WHERE (SkillDetailID <> 0 OR SkillDetailID IS NOT NULL)  AND (SkillID IS NOT NULL OR SkillID<>0) )  
        BEGIN    
       UPDATE [dbo].SkillDetail  
       SET SkillID = a.SkillID  
       ,[SkillLevelID] = a.SkillLevelID  
       ,[LastUsed]  = a.LastUsed  
       ,[YearsUsed] = a.YearsUsed  
         FROM @Skills a  
      WHERE a.SkillDetailID <> 0  AND a.SkillDetailID IS NOT NULL  
       AND a.SkillDetailID = SkillDetail.SkillDetailID  
       AND (a.SkillID IS NOT NULL OR a.SkillID<>0)  
  
          END     
  
   IF  Exists (Select 1 from @Skills  WHERE (SkillDetailID = 0 OR SkillDetailID IS NULL) AND (SkillID IS NOT NULL OR SkillID >0 ) )  
     BEGIN   
  
           DECLARE @OldSkillDetail INT =(SELECT top 1 SkillDetailID 
		               FROM [SkillDetail] WITH (NOLOCK) order by 1 desc) 


    INSERT INTO [dbo].[SkillDetail]  
         ([SkillID]  
         ,[SkillLevelID]  
         ,[LastUsed]  
         ,[YearsUsed]  
         ,[SkillsID]  
         ,[CompanyID])  
     SELECT a.SkillID  
       ,a.SkillLevelID  
       ,a.LastUsed  
       ,a.YearsUsed  
       ,@SkillsID  
       ,@CompanyID  
      FROM @Skills a  
      WHERE (a.SkillDetailID = 0 OR a.SkillDetailID IS NULL)  
       AND (a.SkillID IS NOT NULL OR a.SkillID<>0)  
       AND a.SkillID  NOT IN(SELECT SkillID from SkillDetail WITH (NOLOCK) WHERE SkillsID=@SkillsID)  
  
  
           DECLARE @NewSkillDetail INT =0  
  
           SET  @NewSkillDetail=IDENT_CURRENT('SkillDetail')  
     
        
               IF OBJECT_ID(N'tempdb..#TempSkillDetail') IS NOT NULL  
         BEGIN  
   DROP TABLE #TempSkillDetail  
      END    
  
                CREATE TABLE #TempSkillDetail   
                            (  
                            ID INT IDENTITY (1,1),  
                            [SkillDetailID] [int] NULL,  
                            [SkillID] [int] NULL,  
                            [SkillLevelID] [int] NULL,  
                            [LastUsed] [int] NULL,  
                            [YearsUsed] [numeric](5, 2) NULL  
                            )  
             
                INSERT INTO #TempSkillDetail  
                SELECT SkillDetailID  
                    ,SkillID  
                    ,SkillLevelID  
                    ,LastUsed  
                    ,YearsUsed  
                FROM SkillDetail WITH (NOLOCK) WHERE SkillDetailID BETWEEN @OldSkillDetail AND @NewSkillDetail  
    
            
      SET @count= (select count(*) from  #TempSkillDetail)  
      SET @Counter=1  
  
  
     WHILE ( @Counter <=@count )  
                      BEGIN                      
                                 SELECT @SkillDetailID=[SkillDetailID]  
                                    FROM #TempSkillDetail  
                                     WHERE ID=@Counter  
                                   
                       SET @PriorityLevel =( SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK)   
                         WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))  
  
        IF @PriorityLevel IS NULL   
          BEGIN   
          SET @PriorityLevel =1  
          END   
                               
                        IF(@SkillDetailID <> 0)  
                        BEGIN  
                         EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, @UserID  
                        END  
  
                    SET @Counter=@Counter+1     
       
         END  
    END  
  END 


  END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

