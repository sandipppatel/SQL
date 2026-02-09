CREATE PROCEDURE [Beta_Usp_Career_RequirementMatches_OfferAccepted]
--Author		: Haresh Kyada
--Created On	: 12/26/2018
--Description	: Offer accepetd Get all by candidate
--Parameters	: EXEC  [dbo].[Beta_Usp_Career_RequirementMatches_OfferAccepted] @PageNo = 1,@PageSize = 50,@ActionID=7,@CandidateID=1242718,@ClientAccountTypeID =1,@CompanyID=1
@PageNo              INT     = 1,
@PageSize            INT     = 20,
@ActionID            INT     = 6,
@CandidateID         INT     = NULL,
@ClientAccountTypeID INT     = 1,
@CompanyID           TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             IF @PageSize IS NULL
                 SET @PageSize = 10;
             DECLARE @firstRecord INT;
             SET @firstRecord = (@pageNo - 1) * @pageSize;
             SELECT RM.RequirementID,				
                    OAM.HiringStatusID,
                    HSM.HiringStatusText,                    
                    IsHired = CASE
                                  WHEN Hired.CandidateID > 0
                                  THEN 1
                                  ELSE 0
                              END,
				CLM.ClientName,
                    COUNT(S.SelectionID) OVER() TotalCount
				,CASE WHEN (UM.DisplayUserName IS NULL OR UM.DisplayUserName = '') THEN 'Aashita Patel' ELSE UM.DisplayUserName END as OBRepresentative
				,CASE WHEN UM.Extension is not null AND UM.Extension != '' then  
				    CONCAT('908-704-8843 X ',UM.Extension) 
				    ELSE '908-704-8843'
				    END AS WorkPhone
				,Email = 'hr@rangam.com'
				,Fax =  '877-388-1858'
             FROM Selection S WITH (NOLOCK)
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID = OAM.PayRateTypeID --submission details join
                  LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID = S.SelectionID
                                                                     AND subMS.ActionTaken = 7
			   LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = subMS.MultipleSelectionID
			   LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAT.OfferAcceptedID
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = OBET.UserID --end of submission details join
                  --req details
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
                  LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID --candidate flags
                  LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK) ON CF.CandidateID = s.CandidateID
                  LEFT JOIN Beta_vw_HiredCandidateList Hired WITH (NOLOCK) ON Hired.CandidateID = s.CandidateID
                  LEFT JOIN Beta_vw_Candidate_Flags flags WITH (NOLOCK) ON flags.CandidateID = s.CandidateID
             WHERE SS.ActionID = @ActionID
                   AND MS.ActionTaken = @ActionID
                   AND S.CandidateID = @CandidateID
             ORDER BY MS.ActionTakenDate DESC
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

