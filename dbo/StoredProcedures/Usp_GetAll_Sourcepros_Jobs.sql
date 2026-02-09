  
CREATE PROCEDURE [Usp_GetAll_Sourcepros_Jobs]  
/*    -- =============================================  
    -- Author     : Surbhi Yadav  
    -- Create date: 3/10/2021  
    -- Description: To get SOURCEPROS jobs   
    -- Parameters : EXEC Usp_GetAll_Sourcepros_Jobs @Source='SourcePros',@PageNo=1,@PageSize=50,@SearchString='""', @OrderBy = 'MatchCandidateCount'  
    --              EXEC Usp_GetAll_Sourcepros_Jobs NULL,NULL,1,0,NULL  
    -- =============================================  
 Change History  
    -- =============================================  
 Sr.  UpdatedBy Date   Desc.  
    -- Updates:   
    --   Brett - Mar 20, 2021 - Cleaned up and aligned things to make it easier to read; cleaned up the ClientID Search Logic   
    --           since it did not seem to be accounting when values were not present.  
 -- Sandip - 24Sep2021 - Write Code for displaying MatchCandidateCount and sorting with MatchCandidateCount  
    -- ============================================= */  
    -- Add the parameters for the stored procedure here   
--DECLARE  
    @Source         VARCHAR(100) = 'SourcePros',   
 @ClientID  INT = 0,    
    @PageNo         INT = 1,  
    @PageSize       INT = 150,  
    @SearchString   VARCHAR(100) = '""',  
    @LAIScore       VARCHAR(10) = 0,  
    @JAIScore       VARCHAR(10) = 0,  
 @StateName  VARCHAR(100) = NULL,  
 @OrderBy  VARCHAR(50)  = 'Client',  -----MatchCandidateCount  
 @SortBy   BIT          = 0 --Asc=0 ,desc=1  
AS  
BEGIN  
 BEGIN TRY  
    SET NOCOUNT ON;  
    DECLARE @firstRecord INT, @Count INT  = 0 , @Keywords VARCHAR(120) = ''  
  
    IF (@PageSize = 0)  
 BEGIN  
        SELECT @PageSize = Count(0) FROM DBO.RequirementMaster WITH (NOLOCK)  
    END  
    SET @firstRecord = (@pageNo - 1) * @pageSize  
  
 IF (@Keywords IS NULL OR @Keywords = '' OR @Keywords = '""')  
 BEGIN  
  SET @Keywords = '""'  
 END  
 --ELSE   
 --BEGIN  
 SET @Keywords = @SearchString  ;--[dbo].[udf_ProperStringforFullTextSearch](@SearchString)  
 --END  
  
 IF @LAIScore =  0   
  BEGIN  
   SET @LAIScore = null  
  END  
 IF @JAIScore =  0   
  BEGIN  
   SET @JAIScore = null  
  END   
  
  
  SELECT  @Count = COUNT(1)  
                     FROM DBO.[RequirementMaster] RM WITH (NOLOCK)  
                          INNER JOIN DBO.JobTitleMaster JT WITH (NOLOCK) ON RM.JobtitleID = JT.JobTitleID  
                          INNER JOIN DBO.[ClientMaster] CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID  
                          LEFT JOIN DBO.[RequirementIndicator] RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID  
                          LEFT JOIN DBO.[RequirementLocation] AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID  
                          LEFT JOIN DBO.[Beta_vw_AddressDetail] AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID  
                     WHERE EXISTS (Select 1 from DBO.RequirementStatusTxn RST WITH (NOLOCK) where RM.RequirementID = RST.RequirementID  and RST.Statusid  in (1,6,11))  
      AND   
       (((@Keywords <> '""')  
                            AND Contains(JT.JobTitleText ,@Keywords)  
                                 OR CONTAINS(RM.RequirementJobDescription ,@Keywords))  
                           OR ((@Keywords = '""')  
                               AND (1 = 1)))  
      AND ((@ClientID > 0  
                                AND RM.ClientID = @ClientID)  
                               OR ((@ClientID IS NULL   
                                    OR @ClientID = 0)  
                                   AND RM.ClientID <> 110 ))  
      AND  ((@LAIScore IS NULL  
                                AND 1 = 1)  
                               OR (ROUND(RI.TAI, 0) >= CAST(@LAIScore AS DECIMAL)))  
                     AND ((@JAIScore IS NULL  
                                AND 1 = 1)  
                               OR (ROUND(RI.AAI, 0) >= CAST(@JAIScore AS DECIMAL)))  
      AND (((@StateName Is not NULL AND @StateName <> '')  
                                AND AM.StateName = @StateName)  
                               OR ((@StateName IS NULL OR @StateName = '')  
                                   AND 1 = 1));  
  
  
     SELECT RM.RequirementID AS JobID,  
                            CM.ClientName AS Client,  
                            JT.JobTitleText AS JobTitle,  
                            'SourcePros' AS Source,  
                            RM.RequirementJobDescription AS JobDescription,  
                            AM.BaseAddress AS Location,  
                            0 AS AAIScore,  
                            RI.AAI AS JAIScore,  
                            0 AS DAIScore,  
                            0 AS NAIScore,  
                            RI.TAI AS LAIScore,  
                            0 AS TAIScore,  
                            0 AS RequirementID,  
                            @Count AS TotalCount,   
       RI.ScoreDate,  
       ZipCode = AM.ZIPCode,  
       CityID = AM.CityID,  
       CityName = AM.CityName,  
       StateID = AM.StateID,  
       StateShortName = AM.StateShortName,  
       CountryID = AM.CountryID,  
       MCan.MatchCandidateCount   
         
     FROM DBO.[RequirementMaster] RM WITH (NOLOCK)  
                          INNER JOIN DBO.JobTitleMaster JT WITH (NOLOCK) ON RM.JobtitleID = JT.JobTitleID  
                          INNER JOIN DBO.[ClientMaster] CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID  
                          LEFT JOIN  DBO.[RequirementIndicator] RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID  
                          LEFT JOIN DBO.[RequirementLocation] AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID  
                          LEFT JOIN DBO.[Beta_vw_AddressDetail] AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID  
        LEFT JOIN   
        (Select r.RequirementID , Count(1) as MatchCandidateCount   
        from [TalentArbor].dbo.ResumeMatch r WITH(NOLOCK)   
        where  Score >= 25  AND [requirementSourceID] = 2   
          GROUP BY r.RequirementID having Count(1) > 0  
       ) as MCan ON MCan.RequirementID = RM.RequirementID  
  
  
                     WHERE EXISTS (Select 1 from DBO.RequirementStatusTxn RST WITH (NOLOCK) where RM.RequirementID = RST.RequirementID  and RST.Statusid  in (1,6,11))  
      AND   
       (((@Keywords <> '""')  
                            AND Contains(JT.JobTitleText ,@Keywords)  
                                 OR CONTAINS(RM.RequirementJobDescription ,@Keywords))  
                           OR ((@Keywords = '""')  
                               AND (1 = 1)))  
      AND ((@ClientID > 0  
                                AND RM.ClientID = @ClientID)  
                               OR ((@ClientID IS NULL   
                                    OR @ClientID = 0)  
                                   AND RM.ClientID <> 110 ))  
      AND  ((@LAIScore IS NULL  
                                AND 1 = 1)  
                               OR (ROUND(RI.TAI, 0) >= CAST(@LAIScore AS DECIMAL)))  
                     AND ((@JAIScore IS NULL  
                                AND 1 = 1)  
                               OR (ROUND(RI.AAI, 0) >= CAST(@JAIScore AS DECIMAL)))  
      AND (((@StateName Is not NULL AND @StateName <> '')  
                                AND AM.StateName = @StateName)  
                               OR ((@StateName IS NULL OR @StateName = '')  
                                   AND 1 = 1))  
      ORDER BY CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 0  
                                       THEN CM.ClientName  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'Client'  
                                            AND @SortBy = 1  
                                       THEN CM.ClientName  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 0  
                                       THEN CAST(ROUND(ISNULL(RI.TAI, 0), 0) AS INT)  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'LAI'  
                                            AND @SortBy = 1  
                                       THEN CAST(ROUND(ISNULL(RI.TAI, 0), 0) AS INT)  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 0  
                                       THEN CAST(ROUND(ISNULL(RI.AAI, 0), 0) AS INT)  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'JAI'  
                                            AND @SortBy = 1  
                                       THEN CAST(ROUND(ISNULL(RI.AAI, 0), 0) AS INT)  
                                   END DESC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 0  
                                       THEN CAST(ROUND(ISNULL(MCan.MatchCandidateCount, 0), 0) AS INT)  
                                   END ASC,  
                                   CASE  
                                       WHEN @OrderBy = 'MatchCandidateCount'  
                                            AND @SortBy = 1  
                                       THEN CAST(ROUND(ISNULL(MCan.MatchCandidateCount, 0), 0) AS INT)  
                                   END DESC  
  
     Offset @firstRecord rows  
     FETCH NEXT @pageSize rows ONLY  
     OPTION (RECOMPILE);  
  
END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

