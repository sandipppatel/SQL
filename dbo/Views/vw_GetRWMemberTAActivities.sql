CREATE View [dbo].[vw_GetRWMemberTAActivities]    
 -- =============================================        
 -- Author  : Sandip Patel    
 -- Create date : 16 Dec 2025        
 -- Description : Get all RangamWorks candidates Activation Summary    
 -- =============================================        
 -- UPDATE:      
 -- 16 Dec 2025  Sandip Patel   Initial version  
 -- 22 Jan 2026  Sandip Patel.  Add SavedJob Count Login 
 -- =============================================        
AS    
WITH CNA as (    
Select LinkID,  
ViewJobs=(SELECT Count(1) FROM CandidateRequirementActivityTxn SR1 WITH(NOLOCK) 
            WHERE SR1.CandidateID = vwCand.CandidateID AND SR1.JobActivityTypeID = 4 And SR1.Requirementid IS not null),
SavedJobs=(SELECT Count(1) FROM CandidateRequirementActivityTxn SR1 WITH(NOLOCK) 
            WHERE SR1.CandidateID = vwCand.CandidateID AND SR1.JobActivityTypeID = 2),              
Assessment = (  SELECT Count(1)    
      FROM [dbo].MultipleSelection MS WITH (NOLOCK)    
      INNER JOIN [dbo].Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
      INNER JOIN [dbo].SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
      INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
      INNER JOIN [dbo].ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
      WHERE SS.ActionID in(1,2) AND RM.ClientID <> 110    
      AND  S.CandidateID = vwCand.CandidateID    
     ),    
 Submissions = (  SELECT Count(1)    
      FROM [dbo].MultipleSelection MS WITH (NOLOCK)    
      INNER JOIN [dbo].Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
      INNER JOIN [dbo].SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
      INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
      INNER JOIN [dbo].ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
      WHERE     MS.ActionTaken = 3 AND SS.ActionID >= 3 AND RM.ClientID <> 110    
      AND  S.CandidateID = vwCand.CandidateID    
     ),    
    [InterviewsScheduled] = ( SELECT  Count(1)    
       FROM [dbo].MultipleSelection MS WITH (NOLOCK)    
      INNER JOIN [dbo].InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID    
      INNER JOIN [dbo].InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID    
      INNER JOIN [dbo].Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
      INNER JOIN [dbo].SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
      INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
      WHERE     MS.ActionTaken = 5 AND SS.ActionID >= 5 AND SS.ActionID NOT IN (8, 9, 10) AND RM.ClientID <> 110    
       AND IM.InterviewResultID IN (1,6,7,8)    
       AND  S.CandidateID = vwCand.CandidateID    
        
    ),    
    [InterviewsCompleted] = ( SELECT  Count(1)    
       FROM [dbo].MultipleSelection MS WITH (NOLOCK)    
      INNER JOIN [dbo].InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID    
      INNER JOIN [dbo].InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID    
      INNER JOIN [dbo].Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
      INNER JOIN [dbo].SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
      INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
      WHERE     MS.ActionTaken = 5 AND SS.ActionID >= 5 AND SS.ActionID NOT IN (8, 9, 10) AND RM.ClientID <> 110    
       AND IM.InterviewResultID = 3    
       AND  S.CandidateID = vwCand.CandidateID    
        
    ),     
    [JobOffer] = (SELECT Count(1)    
    FROM [dbo].MultipleSelection MS WITH (NOLOCK)    
    INNER JOIN [dbo].Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN [dbo].OfferReceivedTxn OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN [dbo].OfferReceivedMaster OAM WITH (NOLOCK) ON OAM.OfferReceivedID = OAT.OfferReceivedID    
    INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
    WHERE  MS.ActionTaken = 6 AND RM.ClientID <> 110    
      AND  s.CandidateID = vwCand.CandidateID    
    ),    
    Hired = (SELECT Count(1)    
    FROM [dbo].MultipleSelection MS WITH (NOLOCK)    
    INNER JOIN [dbo].Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN [dbo].OfferAcceptedTxn OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN [dbo].OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    LEFT JOIN [dbo].Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = OAT.OfferAcceptedTXNID    
    INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID    
    WHERE   MS.ActionTaken = 7 AND OAM.HiringStatusID = 2 AND RM.ClientID <> 110     
      AND  s.CandidateID = vwCand.CandidateID    
    )     
    FROM CandidateRangamWorksTxn CRW WITH(NOLOCK)    
    INNER JOIN CandidateMaster vwCand WITH(NOLOCK) ON CRW.CandidateID = vwCand.CandidateID    
    Where vwCand.LinkID is not null      
    )    
    SELECT  LinkID,  
 SUM(ViewJobs) as ViewJobs,
 Sum(SavedJobs) as SavedJobs,
 SUM(Assessment) as Assessment,  
   SUM(Submissions) as Submissions,    
   SUM([InterviewsScheduled]) as [InterviewsScheduled],    
   SUM([InterviewsCompleted]) as [InterviewsCompleted],    
   SUM([JobOffer]) as [JobOffer],    
   SUM(Hired) as Hired    
    FROM CNA    
   --WHERE Linkid = 'D353B699-F4E1-430A-BA51-00BC1BC4EFF6'    
   GROUP BY LinkID

GO

