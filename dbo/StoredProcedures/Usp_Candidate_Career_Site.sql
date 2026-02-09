

CREATE PROCEDURE [Usp_Candidate_Career_Site]
	
/*
Author		: Haresh Kyada
Updated On	: 09/08/2016
Description	: List of candidate who apply or register from career Site

*/

@PageNo              INT           = 1,
@PageSize            INT           = 10,
@SearchString        VARCHAR(2000) = '""',
@FilterBy            INT           = 0,
@CandidateFlagStatus INT           = 0,
@OrderBy             VARCHAR(50)   = 'CreatedDate',
@SortBy              VARCHAR(5)    = 'DESC',
@StartDate           DATETIME      = NULL,
@EndDate             DATETIME      = NULL,
@RequirementID       INT           = 0,
@ClientID            INT           = 0
AS
     BEGIN
         BEGIN TRY
             BEGIN
                 SET NOCOUNT ON;
                 IF @CandidateFlagStatus = 1
                     BEGIN
                         DECLARE @FlagID INT= 12; --RCI Flag(career Site)
                         --EXEC Usp_Candidate_FilterDetails @PageNo,@PageSize,@SearchString,0,@FlagID,@OrderBy,@SortBy
                         EXEC Usp_Candidate_WithRegistered_FilterDetails
                              @PageNo,
                              @PageSize,
                              @SearchString,
                              @FlagID,
                              @OrderBy,
                              @SortBy,
							  @StartDate,
							  @EndDate,
							  @RequirementID,
							  @ClientID;
                     END;
                 ELSE
                 IF @CandidateFlagStatus = 2
                     BEGIN
                         DECLARE @FirstRec INT;
                         SELECT @FirstRec = (@PageNo - 1) * @PageSize;
                         IF(@SearchString IS NOT NULL
                            AND @SearchString <> ''
                            AND @SearchString <> '""')
                             BEGIN
                                 ;WITH CTCount
                                      AS(SELECT DISTINCT
                                                RCC.RCICandidateID,
                                                RCC.Email,
                                                RCC.CreatedDate                                ,								
                                                --,CM.Email
                                                CM.CandidateID,
                                                ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), RCC.Email) AS CandidateName
                                         FROM RCICandidate RCC WITH (NOLOCK)
                                              LEFT JOIN RCICandidateTxn RCT WITH (NOLOCK) ON RCC.RCICandidateID = RCT.RCICandidateID
                                      LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = RCT.RequirementID
                                      LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.Email = RCC.Email
                                      LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                                         WHERE (CONTAINS(rcc.FileContent, @SearchString)
											OR
										CONTAINS((cm.Email, cm.Home, cm.Mobile, cm.FirstName) , @SearchString)
											OR
										CONTAINS(JTM.JobTitleText , @SearchString)
											OR
										CONTAINS(rm.RequirementCode, @SearchString)
											)                                       
                                       AND CAST(CM.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, CM.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, CM.CreatedDate) AS DATE)
                                       AND ((@RequirementID > 0
                                             AND RCT.RequirementID = @RequirementID)
                                            OR (@RequirementID <= 0
                                                AND 1 = 1))
                                       AND ((@ClientID > 0
                                             AND RM.ClientID = @ClientID)
                                            OR (@ClientID <= 0
                                                AND 1 = 1)))
                                      SELECT RCICandidateID,
                                             Email,
                                             CreatedDate,
                                             CandidateID,
                                             CandidateName,
                                             (COUNT(1) OVER()) AS TotalCount
                                      FROM CTCount
                                      ORDER BY CreatedDate DESC 
													
                                      --CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='ASC' THEN  RCC.CreatedDate
                                      --	END ASC,
                                      --CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='DESC' THEN  RCC.CreatedDate
                                      --	END DESC,
                                      --CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN  Email
                                      --	END ASC,
                                      --CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN  Email
                                      --	END DESC,
                                      --CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC' THEN  Email
                                      --	END ASC,
                                      --CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN  Email
                                      --	END DESC
                                      OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                                      OPTION(RECOMPILE);
                             END;
                         ELSE
                             BEGIN
                                 WITH CTCount
                                      AS(SELECT DISTINCT
                                                RCC.RCICandidateID,
                                                RCC.Email,
                                                RCC.CreatedDate                                ,								
                                                --,CM.Email
                                                CM.CandidateID,
                                                ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), RCC.Email) AS CandidateName,
                                                (COUNT(1) OVER()) AS TotalCount
                                         FROM RCICandidate RCC WITH (NOLOCK)
                                              LEFT JOIN RCICandidateTxn RCT WITH (NOLOCK) ON RCC.RCICandidateID = RCT.RCICandidateID
                                      LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = RCT.RequirementID
                                      LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.Email = RCC.Email
                                      LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
									  WHERE CAST(CM.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, CM.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, CM.CreatedDate) AS DATE)
                                       AND ((@RequirementID > 0
                                             AND RCT.RequirementID = @RequirementID)
                                            OR (@RequirementID <= 0
                                                AND 1 = 1))
                                       AND ((@ClientID > 0
                                             AND RM.ClientID = @ClientID)
                                            OR (@ClientID <= 0
                                                AND 1 = 1))
												)
                                      SELECT RCICandidateID,
                                             Email,
                                             CreatedDate,
                                             CandidateID,
                                             CandidateName,
                                             (COUNT(1) OVER()) AS TotalCount
                                      FROM CTCount
                                      ORDER BY CreatedDate DESC
                                      --CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='ASC' THEN  RCC.CreatedDate
                                      --	END ASC,
                                      --CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='DESC' THEN  RCC.CreatedDate
                                      --	END DESC,
                                      --CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN  Email
                                      --	END ASC,
                                      --CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN  Email
                                      --	END DESC,
                                      --CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC' THEN  Email
                                      --	END ASC,
                                      --CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN  Email
                                      --	END DESC
                                      OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                                      OPTION(RECOMPILE);
                             END;
                     END;
             END;
         END TRY
         BEGIN CATCH
             IF(@@ERROR <> 0)
                 EXEC uspErrorHandling;
         END CATCH;
     END;

GO

