
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_GetHeadCount]               
 /*              
 Author  : Haresh Kyada.              
 Created On : 12/05/2025  
 ----------------------------------------------
 Change History
 Srno		ChangedDate			Changed By				DESC
 1			24-Jun-2025			Sandip Patel.			Date Range condition is updated. and Commented the unwanted code.
*/              
 @StartDate DATETIME = NULL              
 ,@EndDate DATETIME = NULL              
 ,@CompanyID INT = 0              
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY              
AS              
BEGIN              
 BEGIN TRY              
  SET NOCOUNT ON;              
                 
  --SELECT COUNT(1)    
  --          FROM Selection S WITH (NOLOCK)    
  --              INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID    
  --              INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
  --              INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
  --              INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID    
  --              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID    
  --              INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
  --              INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
  --              LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
  --              INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
  --              LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
  --              LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID     
  --              LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID 
  --              LEFT JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1  
  --              LEFT JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3 
  --              LEFT OUTER JOIN    
  --         (    
  --             SELECT EmploymentOATXNID,    
  --                    EmploymentExpectedEndDate AS EEDate,    
         
  --                    ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank    
  --             FROM EmploymentEnd    
  --         ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
  --                      AND enddate.destrank = 1    
  --         WHERE SS.CompanyID = @CompanyID   
  --               AND SS.ActionID = 7    
  --               AND MS.ActionTaken = 7    
  --               AND CL.ClientID <> 110    
  --               AND (HSM.HiringStatusID = 2)  
  --          AND (    
		--		 (    
		--		 CAST(E.EmploymentStartDate AS DATE) <= CAST(@StartDate AS DATE)    
		--		  AND CAST(enddate.EEDate AS DATE) >= CAST(@EndDate AS DATE)    
		--		 ) 
		--		 OR (    
		--			(CAST(E.EmploymentStartDate AS DATE) Between CAST(@StartDate AS DATE)    
		--					and CAST(@EndDate AS DATE))
		--		 OR
		--			(CAST(enddate.EEDate AS DATE) Between CAST( @StartDate AS DATE)    
		--					and CAST(@EndDate AS DATE))
		--		 )    
		--		)       


                    
   SELECT  HeadCount = COUNT(1)    
	FROM [dbo].[VW_ActiveHeadCount] vwahc     
	WHERE 
	(    
     (    
     CAST(vwahc.EmploymentStartDate AS DATE) <= CAST(@StartDate AS DATE)    
      AND CAST(vwahc.EEDate AS DATE) >= CAST(@EndDate AS DATE)    
     ) 
	 OR (    
		(CAST(vwahc.EmploymentStartDate AS DATE) Between CAST(@StartDate AS DATE)    
				and CAST(@EndDate AS DATE))
	 OR
		(CAST(vwahc.EEDate AS DATE) Between CAST( @StartDate AS DATE)    
				and CAST(@EndDate AS DATE))
     )    
    )    
    
    AND CompanyID = @CompanyID    
    
   -- DROP TABLE #AllReqIDs;       
 SET NOCOUNT OFF              
 END TRY              
 BEGIN CATCH              
  EXEC uspErrorHandling              
 END CATCH;              
END

GO

