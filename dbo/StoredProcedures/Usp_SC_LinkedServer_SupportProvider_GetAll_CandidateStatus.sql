CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_SupportProvider_GetAll_CandidateStatus]  
-- =============================================  
-- Author:        Ravisha Joshi  
-- Create date:   10 Jun 2025  
-- Description:   Get all assigned candidates to the user with count for candidate  
-- =============================================  
/*  
----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.     UpdatedDate     UpdatedBy         Description  
1.        02 Oct 2025    Pradeepji          Optimized the Code -- Remove  Spilt function from where clause.
2.        24 Sep 2025    Sandip Patel       Optimized the code -- Remove View and taken only required fields. 
                                            First, temp table takes only pagesize wise ids list and then takes the detail of thier Ids.
----------------------------------------------------------------------------------------------------  
*/  
@CurrentStatus VARCHAR(200) = NULL,  
@PageNo INT = 1,  
@PageSize INT = 10,  
@CandidateLinkIDs NVARCHAR(MAX) = NULL,  
@CompanyID INT = 0   
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
 DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;         
  


 IF Object_ID('tempdb..#FinalList')IS NOT NULL 
 BEGIN
        DROP table #FinalList;
 END

 ;WITH SList as (
  SELECT           
    S.SelectionID,          
    StatusFilter = CASE           
        WHEN Submit.SubmissionID IS NOT NULL THEN 4          
        WHEN Short.ShortlistedID IS NOT NULL THEN 5          
        WHEN interview.InterviewID IS NOT NULL AND interview.InterviewResultID = 1 THEN 6          
        WHEN interview.InterviewID IS NOT NULL AND interview.InterviewResultID = 3 THEN 7          
        WHEN OfferSent.OfferReceivedID IS NOT NULL THEN 8          
        WHEN Offer.OfferAcceptedID IS NOT NULL THEN 9          
        WHEN MNotSelect.SelectionID IS NOT NULL THEN 10          
        WHEN WithdrawID IS NOT NULL THEN 11          
        WHEN Applied.AppliedBy IS NOT NULL THEN Applied.AppliedBy          
        ELSE 3          
    END         
FROM SingleSelection SS WITH (NOLOCK)          
INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID          
INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID -- ✅ JOIN for LinkID          
INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
LEFT JOIN MultipleSelection Assement WITH (NOLOCK)          
    ON Assement.SelectionID = SS.SelectionID AND Assement.ActionTaken = 2          
OUTER APPLY (          
    SELECT           
        SSA.SelectionID,          
        AppliedBy = CASE           
            WHEN OA.SelectionID IS NOT NULL THEN 1 --candidate applied         
            WHEN OA.SelectionID IS NULL and MSA.CompanyID = AssessmentUser.CompanyID AND AssessmentUser.CompanyID in(1,14) THEN 3  --rangam applied        
             WHEN  OA.SelectionID IS NULL and MSA.CompanyID = AssessmentUser.CompanyID AND AssessmentUser.CompanyID NOT IN (1, 14) THEN 2 --provider applied           
            ELSE 3  --rangam applied    
        END          
    FROM Selection SSA WITH (NOLOCK)          
    INNER JOIN MultipleSelection MSA WITH (NOLOCK) ON MSA.SelectionID = SSA.SelectionID AND MSA.ActionTaken = 2          
    LEFT JOIN UserMaster AssessmentUser WITH (NOLOCK) ON AssessmentUser.UserID = MSA.UserID          
    LEFT JOIN (          
        SELECT           
             SS1.SelectionID         
        FROM CandidateSelfApplied CSA WITH (NOLOCK)          
        INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = CSA.MultipleSelectionID          
        INNER JOIN SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = MS1.SelectionID          
        WHERE SS1.ActionID IN (1,2)                     
        ) AS OA ON OA.SelectionID = SSA.SelectionID          
    WHERE MSA.ActionTaken = 2 AND SSA.SelectionID = S.SelectionID           
) Applied --- ON  Applied.SelectionID = S.SelectionID  
OUTER APPLY (          
    SELECT           
        sTxn.SubmissionID,          
        SNS.SelectionID          
    FROM SubmissionMaster Submit WITH (NOLOCK)          
    INNER JOIN SubmissionTxn sTxn WITH (NOLOCK) ON sTxn.SubmissionID = Submit.SubmissionID          
    INNER JOIN MultipleSelection MSub WITH (NOLOCK) ON MSub.MultipleSelectionID = sTxn.MultipleSelectionID AND MSub.ActionTaken = 3          
    INNER JOIN SingleSelection SNS WITH (NOLOCK) ON SNS.SelectionID = MSub.SelectionID AND SNS.ActionID = 3          
    WHERE SNS.SelectionID = S.SelectionID  
) Submit -- ON Submit.SelectionID = S.SelectionID          
LEFT JOIN (          
    SELECT           
    SS.SelectionID,          
        ShortM.ShortlistedID          
    FROM SingleSelection SS WITH (NOLOCK)          
    INNER JOIN MultipleSelection MShort WITH (NOLOCK) ON MShort.SelectionID = SS.SelectionID AND MShort.ActionTaken = 4          
    LEFT JOIN ShortlistedMaster ShortM WITH (NOLOCK) ON ShortM.MultipleSelectionID = MShort.MultipleSelectionID          
    WHERE SS.ActionID = 4          
) Short ON Short.SelectionID = S.SelectionID          
LEFT JOIN (          
    SELECT           
        iTxn.InterviewID,          
        MInv.SelectionID,          
        IM.InterviewResultID          
    FROM MultipleSelection MInv WITH (NOLOCK)          
    INNER JOIN SingleSelection S WITH (NOLOCK) ON S.SelectionID = MInv.SelectionID AND S.ActionID = 5          
    INNER JOIN InterviewTxn iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = MInv.MultipleSelectionID          
    INNER JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = iTxn.InterviewID          
    WHERE MInv.ActionTaken = 5          
) interview ON interview.SelectionID = S.SelectionID          
LEFT JOIN (          
    SELECT           
        SS.SelectionID,          
        WM.WithdrawID          
    FROM SingleSelection SS WITH (NOLOCK)          
    INNER JOIN MultipleSelection WMS WITH (NOLOCK) ON WMS.SelectionID = SS.SelectionID AND WMS.ActionTaken = 10          
    INNER JOIN WithdrawMaster WM WITH (NOLOCK) ON WM.MultipleSelectionID = WMS.MultipleSelectionID          
    WHERE SS.ActionID = 10          
) Withdraw ON Withdraw.SelectionID = S.SelectionID  

OUTER APPLY(
        SELECT           
            NMS1.SelectionID         
        FROM NotSubmittedMaster NSM WITH (NOLOCK)          
        INNER JOIN MultipleSelection NMS1 WITH (NOLOCK) ON NMS1.MultipleSelectionID = NSM.MultipleSelectionID          
        INNER JOIN SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = NMS1.SelectionID          
        WHERE SS1.ActionID = 8 and SS1.SelectionID = S.SelectionID
        UNION          
        SELECT           
            MS2.SelectionID
        FROM RejectedMaster RJM WITH (NOLOCK)          
        INNER JOIN MultipleSelection MS2 WITH (NOLOCK) ON MS2.MultipleSelectionID = RJM.MultipleSelectionID          
        INNER JOIN SingleSelection SS2 WITH (NOLOCK) ON SS2.SelectionID = MS2.SelectionID          
        WHERE SS2.ActionID = 9  and SS2.SelectionID = S.SelectionID 
        )MNotSelect

LEFT JOIN (          
  SELECT           
        ORM.OfferReceivedID,          
        MOR.SelectionID          
    FROM OfferReceivedMaster ORM WITH (NOLOCK)          
    INNER JOIN OfferReceivedTxn ORTxn WITH (NOLOCK) ON ORTxn.OfferReceivedID = ORM.OfferReceivedID          
    INNER JOIN MultipleSelection MOR WITH (NOLOCK) ON MOR.MultipleSelectionID = ORTxn.MultipleSelectionID AND MOR.ActionTaken = 6          
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MOR.SelectionID          
    WHERE SS.ActionID = 6          
) OfferSent ON OfferSent.SelectionID = S.SelectionID          
LEFT JOIN (          
 SELECT           
        OAM.OfferAcceptedID,          
        SS.SelectionID          
 FROM OfferAcceptedMaster OAM WITH (NOLOCK)          
    INNER JOIN OfferAcceptedTXN OATxn WITH (NOLOCK) ON OAM.OfferAcceptedID = OATxn.OfferAcceptedID          
    INNER JOIN MultipleSelection MOffer WITH (NOLOCK) ON OATxn.MultipleSelectionID = MOffer.MultipleSelectionID          
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MOffer.SelectionID          
    WHERE SS.ActionID = 7          
) Offer ON Offer.SelectionID = S.SelectionID          
WHERE CM.LinkID IS NOT NULL AND  CAST(S.SelectionDate as date) >= CAST('2024-10-01 00:00:00.000' as date)  
     )
     Select * 
        INTO #FinalList
     from SList
     OUTER APPLY (  
            SELECT value AS StatusValue  
            FROM STRING_SPLIT(@CurrentStatus, ',')  
        ) st  
        WHERE   
            (@CurrentStatus IS NOT NULL AND StatusFilter = st.StatusValue)  
            OR (@CurrentStatus IS NULL AND 1 = 1)  
        
      
      
       DECLARE @TotalCount INT  = 0; 
       
       SELECT @TotalCount = Count(1) From #FinalList
         
       SELECT   
            S.CandidateID,  
            MS.MultipleSelectionID,  
            MS.UserID,  
            S.RequirementID,  
            ActionTakenDate = CONVERT(VARCHAR(12), MS.ActionTakenDate, 101),  
            CandidateName = ISNULL(CM.FirstName, '') + ' ' + ISNULL(CM.LastName, ''),  
            JTM.JobTitleText,  
            RLOC.MainAddress AS JobLocation,  
            ISNULL(ROTM.DisplayCaption, 'On-site') AS RemoteJob,  
            RM.RequirementDuration,  
            JType.JobTypeText,  
            CM.LinkID,  
            TalentChannelID = LNK.TalentChannelID  
            ,@TotalCount as TotalCount         
        FROM #FinalList vw  
        INNER JOIN Selection S WITH (NOLOCK)  
            ON S.SelectionID = vw.SelectionID  
        INNER JOIN CandidateMaster CM WITH (NOLOCK)  
            ON CM.CandidateID = S.CandidateID  
        INNER JOIN RequirementMaster RM WITH (NOLOCK)  
            ON RM.RequirementID = S.RequirementID  
        INNER JOIN JobTypeMaster JType WITH (NOLOCK)  
            ON JType.JobTypeID = RM.JobTypeID  
        INNER JOIN JobTitleMaster JTM WITH (NOLOCK)  
            ON JTM.JobTitleID = RM.JobTitleID  
        LEFT JOIN RequirementLocation RL WITH (NOLOCK)  
            ON RM.RequirementID = RL.RequirementID  
        LEFT JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK)  
            ON RL.AddressID = RLOC.AddressID  
        INNER JOIN SingleSelection SS WITH (NOLOCK)  
            ON SS.SelectionID = S.SelectionID  
        INNER JOIN MultipleSelection MS WITH (NOLOCK)  
            ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = SS.ActionID  
        LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK)  
            ON ISNULL(RM.RemoteOptionTypeID, 2) = ROTM.RemoteOptionTypeID AND ROTM.IsActive = 1  
        LEFT JOIN MultipleSelection Assement WITH (NOLOCK)  
            ON Assement.SelectionID = S.SelectionID AND Assement.ActionTaken = 2  
        INNER JOIN LinkedServerMaster LNK WITH (NOLOCK)  
            ON Lnk.CompanyID = RM.CompanyID  
        ORDER BY vw.SelectionID DESC  

  
        DROP TABLE #FinalList;  
  
        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH  
END

GO

