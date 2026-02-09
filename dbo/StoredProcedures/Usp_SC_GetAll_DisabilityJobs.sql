CREATE PROCEDURE [dbo].[Usp_SC_GetAll_DisabilityJobs]  
-- =============================================  
-- Author:  Vaibhavi Raval  
-- Create date: 21 Jan 2020  
-- Description: To get direct jobs for SA ATS AI module  
-- AAI = JAI : TAI = LAI  
-- EXEC [Usp_GetAll_DisabilityJobs] 'Direct Employer',2414,1,100,0,0,0,0  ------J&J Family  
-- EXEC [Usp_GetAll_DisabilityJobs] 'Direct Employer',2933,1,20,0,0,0,0 ----JPMorgan Chase  
-- EXEC [Usp_GetAll_DisabilityJobs] 'Direct Employer',2933,1,20,0,70,70 ----JPMorgan Chase  
-- EXEC [Usp_GetAll_DisabilityJobs] '','',1,20,0,0,0,16  
-- EXEC [Usp_GetAll_DisabilityJobs] '"Other"','SC Johnson',1,20,0,0,0,0  
-- EXEC [Usp_GetAll_DisabilityJobs] 'AI Service','Discover Financial',1,20,0,0,0,0  
-- EXEC [Usp_GetAll_DisabilityJobs] 'SourcePros',39,1,20,0,NULL,NULL  
-- EXEC [Usp_GetAll_DisabilityJobs]  NULL,0,1,20,0,85,85  
-- EXEC [Usp_GetAll_DisabilityJobs]  NULL,0,1,20,0,0,0  
-- EXEC [Usp_GetAll_DisabilityJobs] @Source='Direct Employer',@ClientID=0,@PageNo=1,@PageSize=20,@JobID=0,@LAIScore='0',@JAIScore='0',@StateID=0,@Keywords=NULL,@OrderBy='Client',@SortBy=1  
-- EXEC [Usp_GetAll_DisabilityJobs] @Source='Direct Employer',@ClientID=6857,@PageNo=1,@PageSize=20,@JobID=0,@LAIScore='0',@JAIScore='0',@StateID=0,@Keywords=NULL,@OrderBy='MatchCandidateCount',@SortBy=1  
-- =============================================  
-- Add the parameters for the stored procedure here   
-- Change History   
-- Date   Edited By Desc  
-- 11Mar2021 Surbhi  Add SP for getting SourcePros jobs  
-- 11Mar2021 Sandip  Set manually map with the Direct Emplyee to sourcPros Client , these are JPMC  ,BMS , Pfyzer ,J&J, Abbott , AbbVie , Merck , Novartis Pharmaceuticals,  
-- 24Sep2021 Sandip  Write Code for displaying MatchCandidateCount and sorting with MatchCandidateCount  
----DECLARE  
@Source   VARCHAR(100) = NULL, ---'SourcePros',  
@ClientID INT          = 0,  
@PageNo   INT          = 1,  
@PageSize INT          = 20,  
@JobID    INT          = 0,  
@LAIScore DECIMAL    = 0,  
@JAIScore DECIMAL    = 0,  
@StateID  INT          = 0,  
@Keywords VARCHAR(500) = '""',  
@OrderBy  VARCHAR(50)  = 'MatchCandidateCount',  -----MatchCandidateCount  
@SortBy   BIT          = 1 --Asc=0 ,desc=1  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
    IF @Keywords IS NULL   
    BEGIN  
    SET @Keywords = '""';  
    END  
  
             IF @LAIScore IS NULL  
                BEGIN  
                    SET @LAIScore = 0;  
                END  
             IF @JAIScore IS NULL  
                BEGIN  
                    SET @JAIScore = 0;  
                END  
             IF @Source IS NOT NULL  
                AND @source != '""'  
                AND @Source != ''   
                 BEGIN  
                     SET @Source = '"'+Replace(@Source,'"','')+'"';  
                 END;  
             ELSE  
                 BEGIN  
                     SET @Source = '"Direct Employer"';  
                 END;  
             IF CHARINDEX('Other', @Source) >= 1  
                 BEGIN  
                     SET @Source = 'SCJ';  
                 END;  
  
    IF @OrderBy = 'LAI Score'  
    BEGIN  
     SET @OrderBy = 'LAI'  
    END  
    IF @OrderBy = 'JAI Score'  
    BEGIN  
     SET @OrderBy = 'JAI'  
    END  
             DECLARE @StateNm VARCHAR(100)= '""';  
             IF @StateID > 0  
                 BEGIN  
                     SELECT @StateNm = StateShortName  
                     FROM StateMaster WITH (NOLOCK)  
                     WHERE StateID = @StateID;  
                 END;  
     
  
  
             IF(@PageNo = 0)  
                 BEGIN  
                     SET @PageNo = 1;  
                 END;  
               
             IF(@PageSize = 0)  
                 BEGIN  
                     SET @PageSize = 20;  
                 END;  
  
             DECLARE @firstRecord INT= 1, @Count INT= 0;  
             SET @firstRecord = (@PageNo - 1) * @PageSize;  
  
    IF @keywords != '""'    
     BEGIN  
       SET @Keywords = '"' + Replace(@Keywords,'"','') +'"' ; ------[dbo].[udf_ProperStringforFullTextSearch](@Keywords)  
     END  
  
    --------- SourcePros Jobs Fetched. -------------------------------------------------------------  
             IF @Source = '"Sourcepros"' OR @Source = 'Sourcepros'  
                 BEGIN       
        
      IF @StateID > 0  
       BEGIN  
        SELECT @StateNm = StateName  
        FROM SourcePros.DBO.StateMaster WITH (NOLOCK)  
        WHERE StateID = @StateID;  
       END;   
       IF @StateNm = '""'  
        BEGIN  
         SET @StateNm = null  
        END  
      --SELECT @ClientID as ClientID, @StateNm as StateNm, @LAIScore as LAIScore, @JAIScore as JAIScore  
  
         EXEC SourcePros.DBO.Usp_GetAll_Sourcepros_Jobs   
                       @Source ='SourcePros',  
                       @ClientID = @ClientID,  
                       @PageNo = @PageNo,  
                       @PageSize = @PageSize,  
                       @SearchString = @Keywords,  
       @StateName = @StateNm,  
       @LAIScore = @LAIScore,  
       @JAIScore = @JAIScore,  
       @OrderBy = @OrderBy,  
       @SortBy = @SortBy  
          
                END  
   ELSE IF @Source = '"Direct Employer"' OR @Source = 'Direct Employer' OR @Source = '"AI"' OR @Source = 'AI'  
    BEGIN  
    --Select 'Direct Employerjobs list'  
  
    IF OBJECT_ID('tempdb..#Jobs') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #Jobs;  
                 END;  
     CREATE TABLE #Jobs  
     (JobCollectionID INT,  
      Id              INT IDENTITY(1, 1),  
      Cnt int,  
      MatchCandidateCount INT  
     );  
      
       
  
     DECLARE @JCol TABLE (JobCollectionID INT );  
       
     DECLARE @Client VARCHAR(100)= '""', @AllCount int  = 0, @FirstCount int  = 0;  
     SELECT @Client = Company  
                             FROM JobScrapingCompany WITH (NOLOCK)  
                             WHERE JobScrapingCompanyID = @ClientID;  
                             SET @Client = '"'+ @Client+ '"';  
  
  
    ---- Create variable Table for storing the MatchCandidateCount requirement wise  
    DECLARE @MatchCandidate TABLE(RequirementID INT , MatchCandidateCount INT)  
    INSERT INTO @MatchCandidate (RequirementID , MatchCandidateCount )  
    SELECT r.RequirementID , COUNT(1) as MatchCandidateCount   
    FROM [SourceAbled].dbo.ResumeMatch r WITH(NOLOCK)   
    WHERE Score >= 25  
     AND [RequirementSourceID] = 3   
    GROUP BY r.RequirementID    
    HAVING COUNT(1) > 0  
  
  
---------------------------------------------------------------------------------------------------------------------------------  
---------------------------------------------------------------------------------------------------------------------------------  
---------------------------------------------------------------------------------------------------------------------------------  
    ----- Select @ClientID , @keywords , @stateID , @JAIScore , @LAIScore , @OrderBy, @SortBy, @firstRecord, @Pagesize  
     -------- Get All --------------------------------  
     IF @ClientID = 0 and @keywords = '""' and @stateID = 0 AND @JAIScore = 0 AND @LAIScore = 0  
     BEGIN  
      --Select 'ALL'  
      SELECT @Count = Count(1) FROM JobCollection JC WITH (NOLOCK)   
  
      INSERT INTO #Jobs (JobCollectionID, Cnt, MatchCandidateCount)  
      SELECT JC.JobCollectionID, 0, Mcan.MatchCandidateCount  
       FROM JobCollection JC WITH (NOLOCK)   
        Left JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
        ORDER BY CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 0  
                                       THEN JC.Client  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 1  
                                   THEN JC.Client  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 0  
                                       THEN  JCS.LAI  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.LAI  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.PAI  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.PAI  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 0  
                                       THEN MCan.MatchCandidateCount  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 1  
                                       THEN MCan.MatchCandidateCount  
                                   END DESC                                          
      OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY   
  
      GOTO GetAll;  
     END  
  
     --------Search By Only LAI OR JAI Score --------------------------------  
     IF  @ClientID = 0  and @keywords = '""' and @stateID = 0 AND (@JAIScore > 0 OR @LAIScore > 0)  
     BEGIN  
      --SELECT '@JAIScore > 0 OR @LAIScore > 0'  
      SET @Count = 0  
      SELECT @Count = Count(1)  
        FROM JobCollection JC WITH (NOLOCK)  
        INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        WHERE  ((@JAIScore  > 0 and JCS.PAI is not null  
         AND JCS.PAI >= @JAIScore )  
          OR (@JAIScore  = 0  
           AND 1 = 1))  
         AND ((@LAIScore > 0 and JCS.LAI is not null  
          AND JCS.LAI >= @LAIScore)  
           OR (@LAIScore = 0  
           AND 1 = 1))  
  
      INSERT INTO #Jobs (JobCollectionID, Cnt, MatchCandidateCount)  
      SELECT JC.JobCollectionID, 0, Mcan.MatchCandidateCount  
        FROM JobCollection JC WITH (NOLOCK)  
        INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
        WHERE  ((@JAIScore  > 0 and JCS.PAI is not null  
         AND JCS.PAI >= @JAIScore )  
          OR (@JAIScore  = 0  
           AND 1 = 1))  
         AND ((@LAIScore > 0 and JCS.LAI is not null  
          AND JCS.LAI >= @LAIScore)  
           OR (@LAIScore = 0  
           AND 1 = 1))  
        ORDER BY CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 0  
                                       THEN Client  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 1  
                                       THEN Client  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.LAI  
                              END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.LAI  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.PAI  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.PAI  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 0  
                                       THEN MCan.MatchCandidateCount  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 1  
                                       THEN MCan.MatchCandidateCount  
                                   END DESC                                         
      OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY   
  
      GOTO GetAll;  
    END  
  
    -------- Search By Client --------------------------------  
     IF @ClientID > 0 and @keywords = '""' and @stateID = 0 AND @JAIScore = 0 AND @LAIScore = 0  
     BEGIN  
      --Select 'Client'  
      SELECT @Count = Count(JC.JobCollectionID)  
       FROM JobCollection JC WITH (NOLOCK)   
       Left JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        WHERE CONTAINS(JC.Client , @Client)   
      
         
  
      INSERT INTO #Jobs (JobCollectionID, Cnt, MatchCandidateCount)  
      SELECT JC.JobCollectionID, 0, Mcan.MatchCandidateCount  
       FROM JobCollection JC WITH (NOLOCK)   
        LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
        WHERE CONTAINS(JC.Client , @Client)   
        ORDER BY CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 0  
                                       THEN JC.Client  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 1  
                                       THEN JC.Client  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.LAI   
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.LAI   
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.PAI  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.PAI  
                                   END DESC,  
                    CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 0  
                                       THEN MCan.MatchCandidateCount  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 1  
                                       THEN MCan.MatchCandidateCount  
                                   END DESC                                         
      OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY   
  
      GOTO GetAll;  
     END  
  
    -------- Search By State --------------------------------  
     IF @ClientID = 0 and @keywords = '""' and @stateID > 0 AND @JAIScore = 0 AND @LAIScore = 0  
     BEGIN  
      --Select 'State'  
      SELECT @Count = Count(JC.JobCollectionID)  
       FROM JobCollection JC WITH (NOLOCK)   
      Left JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        WHERE CONTAINS(JC.Location, @StateNm)   
  
      INSERT INTO #Jobs (JobCollectionID, Cnt, MatchCandidateCount)  
      SELECT JC.JobCollectionID, 0, Mcan.MatchCandidateCount  
       FROM JobCollection JC WITH (NOLOCK)   
        LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
        WHERE CONTAINS(JC.Location, @StateNm)   
        ORDER BY CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 0  
                                       THEN JC.Client  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 1  
                                       THEN JC.Client  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.LAI   
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.LAI   
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.PAI  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.PAI  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 0  
                                       THEN MCan.MatchCandidateCount  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 1  
                                       THEN MCan.MatchCandidateCount  
                                   END DESC                                            
      OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY   
  
      GOTO GetAll;  
     END  
  
     -------- Search By Keyword --------------------------------  
     IF @ClientID = 0 and @keywords != '""' and @stateID = 0 AND @JAIScore = 0 AND @LAIScore = 0  
     BEGIN  
      --Select 'Keywords'  
        
  
      SELECT  JC.JobCollectionID INTO #T1212  
       FROM JobCollection JC WITH (NOLOCK)   
       Left JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        WHERE ((CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))   
      SELECT @Count = Count(1) from #T1212 WITH(NOLOCK)  
  
      INSERT INTO #Jobs (JobCollectionID, Cnt, MatchCandidateCount)  
      SELECT JC.JobCollectionID, 0, Mcan.MatchCandidateCount  
       FROM JobCollection JC WITH (NOLOCK)   
        LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
        WHERE EXISTS (select 1 from #T1212 Where #T1212.JobCollectionID = JC.JobCollectionID)  
        ORDER BY CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 0  
                                       THEN JC.Client  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 1  
                                       THEN JC.Client  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.LAI   
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.LAI   
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 0  
                                       THEN JCS.PAI  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 1  
                                       THEN JCS.PAI  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 0  
                                       THEN MCan.MatchCandidateCount  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 1  
                                       THEN MCan.MatchCandidateCount  
                                   END DESC                                            
      OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY   
  
      DROP TABLE #T1212  
  
      GOTO GetAll;  
     END  
  
  
------------------------------------------------------------------------------------------------------------------------  
------------------------------------------------------------------------------------------------------------------------  
------------------------------------------------------------------------------------------------------------------------  
     IF @ClientID > 0   
     BEGIN  
      --Select '@Client Base'  
      INSERT INTO @JCol (JobCollectionID)  
      SELECT JC.JobCollectionID FROM JobCollection JC WITH (NOLOCK)   
      LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        WHERE CONTAINS(JC.Client , @Client)   
  
      SET @FirstCount = 0;   
  
  
     END  
     ELSE  IF  (@JAIScore > 0 OR @LAIScore > 0)  
     BEGIN  
      ---SELECT '@JAIScore > 0 OR @LAIScore > 0 Base'  
      --SET @Count = 0  
      INSERT INTO @JCol (JobCollectionID)  
      SELECT JC.JobCollectionID   
        FROM JobCollection JC WITH (NOLOCK)  
        INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        WHERE  ((@JAIScore  > 0 and JCS.PAI is not null  
         AND JCS.PAI >= @JAIScore )  
          OR (@JAIScore  = 0  
           AND 1 = 1))  
         AND ((@LAIScore > 0 and JCS.LAI is not null  
          AND JCS.LAI >= @LAIScore)  
           OR (@LAIScore = 0  
           AND 1 = 1));  
  
     END  
     ELSE IF @StateID > 0 and  @Keywords != '""'  
     BEGIN  
      ---Select '@State and @Keywords Base'  
      SET @FirstCount = 1  
      --SELECT @FirstCount = Count(1) FROM JobCollection JC WITH (NOLOCK) where CONTAINS(JC.Location, @StateNm)  
      INSERT INTO @JCol (JobCollectionID)  
      SELECT  JC.JobCollectionID FROM JobCollection JC WITH (NOLOCK)   
      INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        WHERE CONTAINS(JC.Location, @StateNm) AND  ((CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))   
  
      SELECT @Count = Count(1) from @JCol   
      SET @FirstCount = @Count  
  
        
     END  
  
  
SearchAll:  
IF @FirstCount > 0  
BEGIN  
     Set @Count = @FirstCount;  
     --Select @FirstCount as FirstCount  
     IF @OrderBy = 'Client' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE  EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                 
                Order by Client asc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'Client' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                                     
                Order by Client desc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'JAI' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                Order by JCS.PAI ASC  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'JAI' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                Order by JCS.PAI  DESC  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'LAI' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                Order by JCS.LAI ASC  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'LAI' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                Order by JCS.LAI desc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'MatchCandidateCount' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                Order by  MCan.MatchCandidateCount ASC  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'MatchCandidateCount' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , @Count, MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                Order by  MCan.MatchCandidateCount  desc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
END   
ELSE  
BEGIN  
--select 'Order by'  
     IF @OrderBy = 'Client' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE  EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
                 
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by Client asc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'Client' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                                     
                
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
  
               -- AND ((@JobID > 0  
               -- AND JC.JobCollectionID = @JobID)  
               --OR (@JobID = 0  
               -- AND 1 = 1))  
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by Client desc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'JAI' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                 
                 
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
                                
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by JCS.PAI  ASC  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'JAI' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                
                
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
  
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by JCS.PAI  desc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'LAI' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
  
                 
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by JCS.LAI ASC  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'LAI' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
  
                 
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by JCS.LAI desc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'MatchCandidateCount' AND @SortBy = 0  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
  
                 
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by MCan.MatchCandidateCount ASC  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
     IF @OrderBy = 'MatchCandidateCount' AND @SortBy = 1  
     BEGIN  
      INSERT INTO #Jobs(JobCollectionID, Cnt, MatchCandidateCount)  
        SELECT JC.JobCollectionID , Count(1) Over(), MCan.MatchCandidateCount  
             FROM JobCollection JC WITH (NOLOCK)  
              INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
              LEFT JOIN @MatchCandidate as MCan ON MCan.RequirementID = JC.JobCollectionID  
              WHERE EXISTS (Select 1 from @JCol j Where j.JobCollectionId = JC.JobCollectionId)  
                
                AND ((@JAIScore  > 0 and JCS.PAI is not null  
                AND JCS.PAI >= @JAIScore )  
               OR (@JAIScore  = 0  
                AND 1 = 1))  
                AND ((@LAIScore > 0 and JCS.LAI is not null  
                AND JCS.LAI >= @LAIScore)  
               OR (@LAIScore = 0  
                AND 1 = 1))  
  
                 
                AND ((@StateID > 0  
                AND CONTAINS(JC.Location, @StateNm))  
               OR (@StateID = 0  
                AND 1 = 1))  
                AND (((@Keywords != '""')  
                AND (CONTAINS(JC.JobDescription , @Keywords)  
                  OR CONTAINS(JC.JobTitle ,@Keywords)))  
               OR ((@Keywords ='""')  
                AND 1 = 1))  
                Order by MCan.MatchCandidateCount desc  
                OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY  
     END;  
  
  
     SELECT top 1 @Count = cnt FROM #JOBS  
  
END  
     --SELECT * FROM #JOBS  
--select ' adsadsad'  
GetAll:  
      
      
       
     SELECT JobID = JC.JobCollectionID,  
                        JC.Client,  
                        JC.JobTitle,  
                        JC.[Source],  
                        JC.Location,  
      JC.ZipCode,  
                        JC.JobDescription,  
                        --            Score AS   
                        AAIScore = CAST(ROUND(ISNULL(JCS.PAI, 0), 0) AS INT),  
                        JAIScore = CAST(ROUND(ISNULL(JCS.PAI, 0), 0) AS INT),  
                        DAIScore = CAST(ROUND(ISNULL(JCS.DAI, 0), 0) AS INT),  
                        NAIScore = CAST(ROUND(ISNULL(JCS.EAI, 0), 0) AS INT),  
                        TAIScore = CAST(ROUND(ISNULL(JCS.LAI, 0), 0) AS INT),  
                        LAIScore = CAST(ROUND(ISNULL(JCS.LAI, 0), 0) AS INT),  
                        RequirementID = 0,  
                        TotalCount = @Count,   
                        ScoreDate = JCS.ScoreDate,  
      MatchCandidateCount  
     FROM #Jobs WITH(NOLOCK)   
     INNER JOIN JobCollection JC WITH (NOLOCK) ON JC.JobCollectionID = #Jobs.JobCollectionID  
     LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
        
     Order by #jobs.ID  
           
       
  
  
    DROP TABLE  #Jobs     
   END                                   
   SET NOCOUNT OFF;  
      END TRY  
     BEGIN CATCH  
           EXEC uspErrorHandling;  
      END CATCH;  
END;

GO

