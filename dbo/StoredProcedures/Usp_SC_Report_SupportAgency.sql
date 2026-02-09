
  
CREATE PROCEDURE[Usp_SC_Report_SupportAgency]
  
/*  
 Author  : JAimin Patel  
 Update date :   
 Description : Get Support Agency Register list details...................  
  Parameters : Exec [Usp_SC_Report_SupportAgency]  1,20,'2024-01-01','2024-12-31',null,1
*/
  
--Declare  
@PageNo    INT      = 1,  
@PageSize  INT      = 20,  
@StartDate DATETIME = NULL,--'2024-01-01',  
@EndDate   DATETIME = NULL,--'2024-12-31',
@SearchString            VARCHAR(1500) = null,  
@CountryID INT = 1,
@CompanyID INT = 0
AS  
     BEGIN  
         BEGIN  
             BEGIN TRY  
                 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
                 SET NOCOUNT ON;  
   IF @SearchString IS NULL OR @SearchString = ''  
                BEGIN  
                    SET @SearchString = '""';  
                END;
  
                 DECLARE @cnt INT= 1, @firstRecord INT;  
                 SET @firstRecord = (@pageNo - 1) * @pageSize;  
                 WITH CTE  
                      AS (SELECT DISTINCT CM.SupportProviderID,  
                                 CM.SupportProviderName as CompanyName,  
                                 SPCT.ContactPersonName AS DisplayUserName,  
                                 SPCT.OfficeNumber AS WorkPhone,  
                                 SPCT.Email AS UserEmail,  
                                 cct.CityName,  
                                 cct.StateName,  
								ISNULL(cct.FullAddress, '') AS Location,
                                 CM.CreatedDate AS StartDate,  
                                 CandidateCount =  
                          (  
                              SELECT COUNT(0)  
                              FROM CandidateMaster candi WITH (nolock)  
							  INNER Join SupportProviderCandidateConnection SPCC WITH (nolock) ON SPCC.SupportProviderID = cm.SupportProviderID
																										AND candi.CandidateID  = SPCC.CandidateID AND SPCC.IsActive = 1
                              WHERE SPCC.SupportProviderID = cm.SupportProviderID  
							  AND ((@CompanyID > 0 AND candi.CompanyID = @CompanyID ) OR (@CompanyID = 0 AND 1=1))
                          ),  
                                 SubmittedCandidate =  
                          (  
                              SELECT COUNT(0)  
                              FROM MultipleSelection Ms WITH (nolock)  
                                   INNER JOIN Selection S WITH (nolock) ON s.SelectionID = ms.SelectionID  
                                   INNER JOIN SubmissionTxn SMT WITH (NOLOCK) ON MS.MultipleSelectionID = SMT.MultipleSelectionID  
                                   INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SMT.SubmissionId = SM.SubmissionID  
                                   INNER JOIN CandidateMaster candi WITH (nolock) ON S.CandidateID = candi.CandidateID                                                                                        
								   INNER Join SupportProviderCandidateConnection SPCC WITH (nolock) ON SPCC.SupportProviderID = cm.SupportProviderID
																										AND candi.CandidateID  = SPCC.CandidateID AND SPCC.IsActive = 1
                              WHERE ms.ActionTaken >= 3  
                                    AND SM.SubmissionStatus = 2
									AND ((@CompanyID > 0 AND candi.CompanyID = @CompanyID ) OR (@CompanyID = 0 AND 1=1))
                          ),  
                                 RequirementAssign =  
                          (  
                              SELECT COUNT(0)  
                              FROM RequirementAssignTxn RST WITH (nolock)
								   INNER JOIN SupportProviderUserTxn SPUT WITH (nolock) ON SPUT.UserID = RST.UserID
                              WHERE SPUT.SupportProviderID = cm.SupportProviderID
							  AND ((@CompanyID > 0 AND RST.CompanyID = @CompanyID ) OR (@CompanyID = 0 AND 1=1))
                          ),  
                                 ROW_NUMBER() OVER(PARTITION BY CM.SupportProviderName ORDER BY X.DisplayUserName) SRNo,  
                                 (  
                              SELECT TOP 1 DisplayUserName  
                              FROM UserMaster WITH (NOLOCK)  
                              WHERE UserID = cm.RCIUserID  
                          ) AS UserName,  
                          (  
                              SELECT TOP 1 DisplayUserName  
                              FROM UserMaster WITH (NOLOCK)  
                              WHERE UserID = cm.VerifyBy  
                          ) AS VerifyBy,  
                                 CASE  
                                     WHEN cm.CreatedBy = 0  
                                     THEN 'Self'  
                                     ELSE  
                          (  
                              SELECT TOP 1 DisplayUserName  
                              FROM UserMaster WITH (NOLOCK)  
                              WHERE UserID = cm.CreatedBy  
                          )  
                                 END AS CreatedBy,  
         CM.IsActive,  
         CM.CreatedDate  
                          FROM SupportProviderMaster CM WITH (NOLOCK)          
		  INNER JOIN SupportProviderWebsite spw WITH (NOLOCK) ON spw.SupportProviderID = CM.SupportProviderID
		  LEFT JOIN SupportProviderContactTxn SPCT WITH (NOLOCK) ON SPCT.SupportProviderID = CM.SupportProviderID
		  LEFT JOIN UserMaster X WITH(NOLOCK) ON X.supportproviderid = CM.supportproviderid AND SPCT.UserID = X.UserID
          LEFT OUTER JOIN (SELECT address.CityName,address.StateShortName,address.FullAddress, address.StateName, cct.supportproviderid, address.CountryID FROM SupportProviderAddressTxn cct WITH (NOLOCK)  
          LEFT JOIN vw_AddressDetail address WITH(NOLOCK) ON address.AddressID = cct.AddressID		  
          ) cct ON cct.supportproviderid = CM.supportproviderid  
          WHERE CM.IsActive = 1
           AND ((@CountryId > 0 AND cct.CountryID = @CountryId ) OR (@CountryId = 0 AND 1=1))
          )  
  
                      SELECT CompanyName,  
                             DisplayUserName,  
                             WorkPhone,  
                             UserEmail,  
                             CityName,  
                             StateName,  
        Location,  
                             CandidateCount,  
                             SubmittedCandidate,  
                             RequirementAssign,  
                             SupportProviderID,
        VerifyBy,  
        CreatedBy,  
        UserName,  
        IsActive,  
        CreatedDate,  
                             COUNT(1) OVER() AS TotalCount  
                      FROM cte  
                      WHERE SRNo = 1 AND  
                             ((@StartDate IS NULL  
                                  OR @EndDate IS NULL  
                                  AND 1 = 1)  
		 OR (CAST(CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))) AND   
         ((@SearchString <> '""' AND isnull(CompanyName,'')+isnull(DisplayUserName,'')+isnull(CreatedBy,'')+isnull(UserName,'')+isnull(WorkPhone,0)+isnull(UserEmail,'')+isnull(CityName,'')+isnull(StateName,'') like '%'+@SearchString+'%')  
    OR (@SearchString = '""' AND 1 = 1))  
                      ORDER BY SupportProviderID DESC  
      OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY;  
                 SET NOCOUNT OFF;  
             END TRY  
             BEGIN CATCH  
                 EXEC uspErrorHandling;  
             END CATCH;  
         END;  
     END;

GO

