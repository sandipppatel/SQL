CREATE PROCEDURE [Usp_Get_DisabilityMatchingJobList]  
-- =============================================  
-- Author:  sandip patel  
-- Create date: 30 Apr 2021  
-- Description: disability matching jobs from subscribe score email  
-- EXEC Usp_Get_DisabilityMatchingJobList 2414, 50,50  
-- =============================================  
-- Add the parameters for the stored procedure here  
--DECLARE   
@ClientID    INT          = 0,  
@JAIScore    INT          = 0,  
@LAIScore    INT          = 0,  
@PageNo      INT          = 1,  
@PageSize    INT          = 10,  
@Email       VARCHAR(150) = NULL, -- 'amitkumar@rangam.com',  
@Source      VARCHAR(50)  = NULL, --'TalentArbor',  
@Keywords    VARCHAR(500) = NULL,  
@CreatedDate DATETIME     = NULL,  
@OrderBy     VARCHAR(50)  = 'LAI Score',  
@SortBy      BIT          = 1 -- 0 - ASC and 1 - DESC  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
         BEGIN TRY  
             SET NOCOUNT ON;  
                
               
  
             DECLARE @TCount INT= 0;  
             DECLARE @JCol TABLE(JobCollectionID INT);  
             DECLARE @ClientJobs TABLE(JobCollectionID INT);  
      
             DECLARE @firstRecord INT;  
             SET @firstRecord = (@pageNo - 1) * @pageSize;  
  
    /*  
    IF @Source = '"Direct Employer"' OR @Source = 'Direct Employer'  
    BEGIN  
  
             IF @ClientID > 0  
                 BEGIN  
                     INSERT INTO @ClientJobs(JobCollectionID)  
                            SELECT JC.JobCollectionID  
                            FROM JobCollection JC WITH (NOLOCK)  
                                 INNER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
                                 INNER JOIN JobScrapingCompany JCom WITH (NOLOCK) ON JCom.Company = JC.Client  
                            WHERE JCom.JobScrapingCompanyID = @ClientID;  
                 END;  
     INSERT INTO @JCol(JobCollectionID)  
                    SELECT JC.JobCollectionID  
                    FROM JobCollection JC WITH (NOLOCK)  
                         LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
                    WHERE EXISTS  
                    (  
                        SELECT 1  
                        FROM @ClientJobs T  
                        WHERE T.JobCollectionID = JCS.JobCollectionID  
                    )  
                          AND ((@LAIScore = 0  
                                AND 1 = 1)  
                               OR (@LAIScore > 0  
                                   AND JCS.LAI >= @LAIScore))  
                          AND ((@JAIScore = 0  
                                AND 1 = 1)  
                               OR (@JAIScore > 0  
                                   AND JCS.PAI >= @JAIScore))  
                          AND NOT EXISTS  
                    (  
                        SELECT 1  
                        FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
                        WHERE SSES.SenderEmail = @Email  
                              AND @ClientID = SSES.JobScrapingCompanyID  
                              AND SSES.JVID = JC.JVID  
                    )  
                          --AND ((@Source IS NULL  
                          --      OR @Source = ''  
                          --      AND 1 = 1)  
                          --     OR (@Source IS NOT NULL  
                          --         AND @Source <> ''  
                          --         AND CONTAINS(JC.Source, @Source)))  
                          --AND ((@keywords <> '""'  
                          --      AND ((CONTAINS(JC.JobDescription, @Keywords)  
                          --            OR CONTAINS(JC.JobTitle, @Keywords))))  
                          --     OR (@keywords = '""'  
                          --         AND 1 = 1))  
       --             UNION ALL  
       --       SELECT JC.JobCollectionID  
       --             FROM JobCollection JC WITH (NOLOCK)  
       --                  LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
       --                  INNER JOIN JobScrapingCompany JCom WITH (NOLOCK) ON JCom.Company = JC.Client  
       --             WHERE JCom.JobScrapingCompanyID = @ClientID  
       --                   AND EXISTS  
       --(  
       -- SELECT 1  
       -- FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
       -- WHERE SSES.SenderEmail = @Email  
       --    AND @ClientID = SSES.JobScrapingCompanyID  
       --    AND SSES.JVID = JC.JVID  
       --    AND CAST(SSES.CreatedDate AS DATE) = CAST(@CreatedDate AS DATE)  
       --)  
       --;  
             SELECT @TCount = COUNT(1)  
             FROM @JCol;  
             --SELECT Count(1) from @JCol;  
             -- Insert statements for procedure here  
  
             SELECT JC.JobCollectionID AS JobID,  
                    JC.Client,  
                    JC.JobTitle,  
                    JC.[Source],  
                    JC.Location,  
                    JC.JobDescription,  
                    --            Score AS   
                    CAST(ROUND(JCS.PAI, 0) AS   INT) AS AAIScore,  
                    CAST(ROUND(JCS.PAI, 0) AS   INT) AS JAIScore,  
                    CAST(ROUND(JCS.DAI, 0) AS   INT) AS DAIScore,  
                    CAST(ROUND(JCS.EAI, 0) AS   INT) AS NAIScore,  
                    CAST(ROUND(JCS.LAI, 0) AS   INT) AS TAIScore,  
                    ISNULL(CAST(ROUND(JCS.LAI, 0) AS INT), 0) AS LAIScore,  
                    0 AS RequirementID,  
                    @TCount AS TotalCount  
             FROM JobCollection JC WITH (NOLOCK)  
                  LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
                  LEFT JOIN JobScrapingCompany JCom WITH (NOLOCK) ON JCom.Company = JC.Client  
             WHERE JCom.JobScrapingCompanyID = @ClientID  
                   AND EXISTS  
             (  
                 SELECT 1  
                 FROM @JCol  
                 WHERE JobCollectionID = JC.JobCollectionID  
             )  
             ORDER BY CASE  
                          WHEN @OrderBy = 'LAI Score'  
                               AND @SortBy = 0  
                          THEN CAST(ROUND(JCS.LAI, 0) AS INT)  
                      END ASC,  
                      CASE  
                          WHEN @OrderBy = 'LAI Score'  
                               AND @SortBy = 1  
                          THEN CAST(ROUND(JCS.LAI, 0) AS INT)  
                      END DESC,  
                      CASE  
                          WHEN @OrderBy = 'JAI Score'  
                               AND @SortBy = 0  
                          THEN CAST(ROUND(JCS.PAI, 0) AS INT)  
                      END ASC,  
                      CASE  
                          WHEN @OrderBy = 'JAI Score'  
                               AND @SortBy = 1  
                          THEN CAST(ROUND(JCS.PAI, 0) AS INT)  
                      END DESC,  
                      CASE  
                          WHEN @OrderBy = 'Client'  
                               AND @SortBy = 0  
                          THEN Client  
                      END ASC,  
                      CASE  
                          WHEN @OrderBy = 'Client'  
                               AND @SortBy = 1  
                          THEN Client  
                      END DESC  
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY  
             OPTION(RECOMPILE);  
    END  
    ELSE   
    */  
    IF @Source = '"TalentArbor"' OR @Source = 'TalentArbor'  
    BEGIN  
      
  
    INSERT INTO @JCol(JobCollectionID)  
    SELECT RM.RequirementID    
        FROM [dbo].[RequirementMaster] RM WITH (NOLOCK)  
        INNER JOIN dbo.RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
        INNER JOIN dbo.RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID   
        WHERE RST.Statusid  in (1,6,11) and  
         RM.ClientID = @ClientID  
        AND RI.TAI >= @LAIScore and AAI >= @JAIScore  
        --AND NOT EXISTS  
        -- (  
        --  SELECT 1  
        --  FROM TalentArborDemo.dbo.SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
        --  WHERE SSES.SenderEmail = @Email  
        --     AND @ClientID = SSES.JobScrapingCompanyID  
        --     AND SSES.JVID = RM.RequirementCode  
        -- )  
    --UNION ALL  
    -- SELECT RM.RequirementID    
    --    FROM [TalentArbor].[dbo].[RequirementMaster] RM WITH (NOLOCK)  
    --    INNER JOIN TalentArbor.dbo.RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
    --    INNER JOIN TalentArbor.dbo.RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID   
    --    WHERE RST.Statusid  in (1,6,11) and  
    --     RM.ClientID = @ClientID  
    --    AND EXISTS  
    --     (  
    --      SELECT 1  
    --      FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
    --      WHERE SSES.SenderEmail = @Email  
    --         AND @ClientID = SSES.JobScrapingCompanyID  
    --         AND SSES.JVID = RM.RequirementCode  
    --         AND CAST(SSES.CreatedDate AS DATE) = CAST(@CreatedDate AS DATE)  
    --     )  
  
     SELECT @TCount = COUNT(1)  
        FROM @JCol;  
  
     SELECT RM.RequirementID AS JobID,  
                    CM.ClientName as Client,  
                    JT.JobTitleText as JobTitle,  
                    @Source as  [Source],  
                    AM.MainAddress as Location,  
                    RM.[RequirementJobDescription] as JobDescription,  
                    --            Score AS   
                    CAST(ROUND(RI.AAI, 0) AS   INT) AS AAIScore,  
                    CAST(ROUND(RI.AAI, 0) AS   INT) AS JAIScore,  
                    CAST(ROUND(RI.DAI, 0) AS   INT) AS DAIScore,  
                    CAST(ROUND(RI.NAI, 0) AS   INT) AS NAIScore,  
                    CAST(ROUND(RI.TAI, 0) AS   INT) AS TAIScore,  
                    ISNULL(CAST(ROUND(RI.TAI, 0) AS INT), 0) AS LAIScore,  
                    0 AS RequirementID,  
                    @TCount AS TotalCount  
             FROM [dbo].[RequirementMaster] RM WITH (NOLOCK)  
      INNER JOIN dbo.RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
      INNER JOIN dbo.RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID   
      INNER JOIN dbo.ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
                        INNER JOIN DBO.JobTitleMaster JT WITH (NOLOCK) ON RM.JobtitleID = JT.JobTitleID  
      LEFT JOIN DBO.[RequirementLocation] AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID  
                        LEFT JOIN DBO.[Beta_vw_AddressDetail] AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID  
      WHERE RST.Statusid  in (1,6,11) and  
         RM.ClientID = @ClientID  
                   AND EXISTS  
             (  
                 SELECT 1  
                 FROM @JCol  
                 WHERE JobCollectionID = RM.RequirementID  
             )  
             ORDER BY CASE  
                          WHEN @OrderBy = 'LAI Score'  
                               AND @SortBy = 0  
                          THEN CAST(ROUND(RI.TAI, 0) AS INT)  
                      END ASC,  
                      CASE  
                          WHEN @OrderBy = 'LAI Score'  
                               AND @SortBy = 1  
                          THEN CAST(ROUND(RI.TAI, 0) AS INT)  
                      END DESC,  
                      CASE  
                          WHEN @OrderBy = 'JAI Score'  
                               AND @SortBy = 0  
                          THEN CAST(ROUND(RI.AAI, 0) AS INT)  
                      END ASC,  
                      CASE  
                          WHEN @OrderBy = 'JAI Score'  
                               AND @SortBy = 1  
                          THEN CAST(ROUND(RI.AAI, 0) AS INT)  
                      END DESC  
     OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY  
     OPTION(RECOMPILE);  
  
  
  
    END  
  
  
         SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
  
     END;

GO

