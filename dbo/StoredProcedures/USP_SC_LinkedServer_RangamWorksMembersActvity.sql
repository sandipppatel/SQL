CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_RangamWorksMembersActvity]             
/*            
 Author  : Sandip Patel 
 Created date: 06-Jan-2026
 Description : Rangamworks Candiate action history
                 
 Parameters : EXEC  [dbo].[USP_SC_LinkedServer_RangamWorksMembersActvity]                     
      @LinkID = NULL, @StartDate = '2025-12-01', @EndDate = '2025-12-31'
            
Update History :-            
------------------------------------------------------------------------------------------------            
SrNo.                        UpdatedDate                  UpdatedBy                     Description            
  
DECLARE 
*/  
 @LinkID uniqueidentifier = NULL,
 @StartDate Datetime  = NULL,
 @EndDate Datetime  = NULL
 AS
 BEGIN
          BEGIN TRY            
             SET NOCOUNT ON;     

			IF @StartDate IS NULL
			BEGIN
				SET @EndDate = null
			END


			;WITH CNA as (
			Select LinkID,vwCand.CandidateID
			FROM CandidateRangamWorksTxn CRW WITH(NOLOCK)
							INNER JOIN CandidateMaster vwCand WITH(NOLOCK) ON CRW.CandidateID = vwCand.CandidateID
					  Where vwCand.LinkID is not null and 
						((@LinkID is NULL and 1 = 1) OR (@LinkID is not null and (
									vwCand.LinkID = @LinkID					
										)))
			)
			Select sub.CandidateID, sub.ActionTakenDate, [Action] = 'Submission'
				from Vw_submission sub
				INNER JOIN CNA ON CNA.CandidateID = sub.CandidateID
				WHERE ((@StartDate IS NULL and 1 = 1) OR (@StartDate IS NOT NULL and 
							(CAST(Sub.ActionTakenDate as date) between CAST(@StartDate as date) and CAST(@EndDate as date))
							))


			UNION ALL

			SELECT INTV.CandidateID, INTV.InterviewDateTime, [Action] = 'InterviewsScheduled'
									 FROM [dbo].[VW_Interview]  INTV WITH (NOLOCK)
									 INNER JOIN CNA ON CNA.CandidateID = INTV.CandidateID
								WHERE INTV.InterviewResultID IN (1,6,7,8)
					AND ((@StartDate IS NULL and 1 = 1) OR (@StartDate IS NOT NULL and 
							(CAST(INTV.InterviewDateTime as date) between CAST(@StartDate as date) and CAST(@EndDate as date))
							))

			UNION ALL

			SELECT INTV.CandidateID, INTV.InterviewDateTime, [Action] =  'InterviewsCompleted'
									 FROM [dbo].[VW_Interview]  INTV WITH (NOLOCK)
									 INNER JOIN CNA ON CNA.CandidateID = INTV.CandidateID
								WHERE INTV.InterviewResultID = 3
					AND ((@StartDate IS NULL and 1 = 1) OR (@StartDate IS NOT NULL and 
							(CAST(INTV.InterviewDateTime as date) between CAST(@StartDate as date) and CAST(@EndDate as date))
							))
			
			UNION ALL


			SELECT offer.CandidateID, offer.ActionTakenDate, [Action] = 'JobOffer'
									 FROM [dbo].[VW_OfferReceived]   offer WITH (NOLOCK)
									 INNER JOIN CNA ON CNA.CandidateID = offer.CandidateID
					AND ((@StartDate IS NULL and 1 = 1) OR (@StartDate IS NOT NULL and 
							(CAST(offer.ActionTakenDate as date) between CAST(@StartDate as date) and CAST(@EndDate as date))
							))
			UNION ALL


			SELECT HR.CandidateID, HR.ActionTakenDate, [Action] = 'Hired'
									 FROM [dbo].VW_Hired   HR WITH (NOLOCK)
									 INNER JOIN CNA ON CNA.CandidateID = HR.CandidateID
					AND ((@StartDate IS NULL and 1 = 1) OR (@StartDate IS NOT NULL and 
							(CAST(HR.ActionTakenDate as date) between CAST(@StartDate as date) and CAST(@EndDate as date))
							))					 					 



         END TRY            
         BEGIN CATCH            
             EXEC uspErrorHandling;            
         END CATCH;            
     END;

GO

