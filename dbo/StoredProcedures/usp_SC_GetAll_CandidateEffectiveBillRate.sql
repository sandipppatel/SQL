CREATE PROCEDURE  [usp_SC_GetAll_CandidateEffectiveBillRate]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 12-FEB-2025 
-- Description : Get All Record of dbo.CandidateEffectiveBillRate  
--Parameters : Exec [usp_SC_GetAll_CandidateEffectiveBillRate]   
-- =============================================  
@PageNo   INT = 1,  
@PageSize INT = 0,  
@Filter   INT = 1,
@CompanyID int =0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             IF(@PageSize = 0)  
                 BEGIN  
                     SELECT @PageSize = COUNT(0)  
                     FROM CandidateEffectiveBillRate WITH (NOLOCK);  
                 END;  
             DECLARE @firstRecord INT;  
			 
             SELECT DISTINCT  
					EM.EmployeeId,  
                    CEBR.CandidateEffectiveBillRateID,  
                    CEBR.EmploymentMasterID,  
                    REPLACE(IsNULL(CM.FirstName, ''), ' ', '')+' '+RTRIM(isnull(CM.LastName, '')) AS EmployeeName,  
                    CEBR.[QBTPayRollTypeID],  
                    QBTPR.[QBTPayRollTypeText],  
                    CEBR.EffectiveBillRate,  
					CEBR.EffectivePayRate,  
                    CEBR.EffectiveDate,  
                    CEBR.Notes,  
                    FCM.ClientName,  
                    CEBR1.IsStatus,  
                    COUNT(0) OVER() TotalCount,  
                    EPSD.EmploymentProjectStatusMasterID  
					,OAM.OfferAcceptedStartDate  
					,ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) AS OfferAcceptedEndDate  
					,CASE WHEN enddate.EEDate >= GETDATE() THEN 'Active' ELSE 'InActive'END AS CurrentStatus  
					,CASE WHEN EM.WeeklyPayroll = 1 THEN 'Yes' ELSE 'No' END AS WeeklyPayrollType  
             FROM CandidateEffectiveBillRate CEBR WITH (NOLOCK)  
                  INNER JOIN [dbo].[QBTPayRollTypeMaster] QBTPR WITH (NOLOCK) ON QBTPR.QBTPayRollTypeID = CEBR.QBTPayRollTypeID  
                  INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = CEBR.EmploymentMasterID  
				  INNER JOIN Employment EMM WITH(NOLOCK) ON EMM.EmploymentOATXNID = CEBR.EmploymentOATXNID  
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID  
				  INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = CEBR.ClientID  
                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON CEBR.EmploymentOATXNID = EPSD.EmploymentOATXNID  
				  LEFT JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.EmploymentOATXNID = CEBR.EmploymentOATXNID  
				  Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID  
				  Inner join OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID  
                  LEFT OUTER JOIN  
					 (  
						 SELECT EmploymentOATXNID,  
								EmploymentExpectedEndDate AS EEDate,  
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
						 FROM EmploymentEnd  
					 ) enddate ON enddate.EmploymentOATXNID = EPSD.EmploymentOATXNID AND enddate.destrank = 1  
                  LEFT OUTER JOIN  
						 (  
							 SELECT IsStatus,  
									CandidateEffectiveBillRateID,  
									RN = ROW_NUMBER() OVER(PARTITION BY CandidateEffectiveBillRateID ORDER BY CreatedDate DESC)  
							 FROM CandidateEffectiveBillRateCommentTxn WITH (NOLOCK)  
						 ) CEBR1 ON CEBR1.CandidateEffectiveBillRateID = CEBR.CandidateEffectiveBillRateID  
                        AND CEBR1.RN = 1  
             WHERE(EPSD.EmploymentProjectStatusMasterID  IN (1,10,11)  
                   OR (enddate.EEDate BETWEEN CAST('2017-12-31' AS DATE) AND CAST(GETDATE() AS DATE)))  
       AND OAM.HiringStatusID = 2  
                   AND ((@Filter = 1  
                        AND CEBR1.IsStatus = 1)  
                       OR (@Filter = 0  
                           AND (CEBR1.IsStatus IN(0, 2)  
                       OR CEBR1.IsStatus IS NULL)))
					   AND CEBR.CompanyID = @CompanyID
             ORDER BY CEBR.EmploymentMasterID,  
                      CEBR.[QBTPayRollTypeID]  
  
             --Offset @firstRecord rows  
             --FETCH NEXT @pageSize rows ONLY  
             OPTION(RECOMPILE);  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

