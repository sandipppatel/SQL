  
CREATE PROCEDURE[usp_SC_GetAll_QBTEmployeeBillRateNotEntered]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 12-FEB-2025  
-- Description : Get All QBT Employee BillRate Not Entered  
-- =============================================  
@ClientID INT = 0
,@CompanyID int =0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
  
             WITH CTE  
                  AS (SELECT DISTINCT  
                             EOTxn.EmploymentOATXNID,  
                             EM.EmploymentMasterID,  
                             REPLACE(IsNULL(CM.FirstName, ''), ' ', '')+' '+RTRIM(isnull(cm.LastName, '')) AS EmployeeName,  
                             QBTPayRollTypeID  
                      FROM Selection S WITH (NOLOCK)  
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID  
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                           INNER JOIN FinanceSourceProsClientMapping Map WITH (NOLOCK) ON Map.ClientID = RM.ClientID  
                           INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON Map.FinanceClientID = FCM.FinanceClientID  
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
                           LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID  
                           LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
                           LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID  
                           INNER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID  
                           LEFT JOIN EmploymentMaster EM WITH (NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID  
                           LEFT OUTER JOIN  
                      (  
                          SELECT EmploymentOATXNID,  
                                 EmploymentExpectedEndDate AS EEDate,  
                                 ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank  
                          FROM EmploymentEnd  
                      ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
                                   AND enddate.destrank = 1  
                           CROSS APPLY  
                      (  
                          SELECT 9 AS QBTPayRollTypeID  
                          UNION  
                          SELECT 10 AS QBTPayRollTypeID  
                      ) x  
                      WHERE SS.ActionID = 7  
                            AND MS.ActionTaken = 7  
							AND OAM.HiringStatusID = 2  
                            AND ISNULL(enddate.EEDate, OAM.OfferAcceptedEndDate) >= '2018-12-25'  
                            AND FCM.FinanceClientID = @ClientID
							AND S.CompanyID = @CompanyID)  
                  --Select * from CTE  
                  ,  
                  SS  
                  AS (  
                  SELECT DISTINCT  
                         CE.EmploymentMasterID,  
                         CE.EmployeeName,  
                         QBPM.QBTPayRollTypeText,  
                         COUNT(0) OVER() TotalCount,  
                         CER.CandidateEffectiveBillRateID,  
                         NULL IsStatus  
                  FROM CTE CE  
                       LEFT JOIN QBTPayRollTypeMaster QBPM WITH (NOLOCK) ON QBPM.QBTPayRollTypeID = CE.QBTPayRollTypeID  
                       LEFT JOIN CandidateEffectiveBillRate CER WITH (NOLOCK) ON CER.EmploymentMasterID = CE.EmploymentMasterID  
                                                                                 AND CER.ClientID = @ClientID
																				 AND CER.CompanyID = @CompanyID
                                                                                 AND QBPM.QBTPayRollTypeID = CER.QBTPayRollTypeID  
                  WHERE CER.CandidateEffectiveBillRateID IS NULL   
                  --CE.EmploymentMasterID = 3370  
  
                  UNION ALL  
                  SELECT DISTINCT  
                         CE.EmploymentMasterID,  
                         CE.EmployeeName,  
                         QBPM.QBTPayRollTypeText,  
                         COUNT(0) OVER() TotalCount,  
                         CER.CandidateEffectiveBillRateID,  
                         CEBR1.IsStatus  
                  FROM CTE CE  
                       LEFT JOIN QBTPayRollTypeMaster QBPM WITH (NOLOCK) ON QBPM.QBTPayRollTypeID = CE.QBTPayRollTypeID  
                       LEFT JOIN CandidateEffectiveBillRate CER WITH (NOLOCK) ON CER.EmploymentMasterID = CE.EmploymentMasterID  
                                                                                 AND CER.ClientID = @ClientID
																				 AND CER.CompanyID = @CompanyID
                                                                                 AND QBPM.QBTPayRollTypeID = CER.QBTPayRollTypeID   
                       LEFT OUTER JOIN  
                  (  
                      SELECT IsStatus,  
                             CandidateEffectiveBillRateID,  
                             RN = ROW_NUMBER() OVER(PARTITION BY CandidateEffectiveBillRateID ORDER BY CreatedDate DESC)  
                      FROM CandidateEffectiveBillRateCommentTxn WITH (NOLOCK)  
                  ) CEBR1 ON CEBR1.CandidateEffectiveBillRateID = CER.CandidateEffectiveBillRateID  
                             AND CEBR1.RN = 1  
                  WHERE CER.CandidateEffectiveBillRateID IS NOT NULL  
                        AND (CEBR1.IsStatus IS NULL  
                             OR CEBR1.IsStatus = 0))  
                  SELECT *  
                  FROM ss  
                  ORDER BY EmployeeName ASC;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

