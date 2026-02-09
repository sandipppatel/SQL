
CREATE PROCEDURE [usp_Get_Prospective] 
/*
Author		:	Nehal
Created ON.	:	01/11/2015
Description :	Get prospective master data along with candidate back ground check and prospective vendor
Parameter	:	exec [usp_Get_ProspectiveMaster] 
					--Will provide you param soon   
*/
 @ProspectiveID INT = 0
 ,@SelectionID INT=0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		IF(@ProspectiveID <> 0)
			
			BEGIN
				SELECT distinct pm.ProspectiveID,
						pm.ContractTypeID,
						pm.ProspectiveDistanceInMiles,
						pm.Amount,						
						pm.PayRateID ,
						pm.[Availability],
						pm.Comments,						
						pVen.VendorID AS [VendorID]
						,S.CandidateID
						,S.RequirementID
						,S.SelectionID
						,ActionID=MS.ActionTaken
						,UserID=MS.UserID
						,RM.ClientID
				FROM [dbo].ProspectiveMaster pm WITH (NOLOCK)
					LEFT OUTER JOIN [dbo].ProspectiveTXN ptxn WITH (NOLOCK) ON pm.ProspectiveID = ptxn.ProspectiveID
					INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=ptxn.MultipleSelectionID
					INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					
					LEFT OUTER JOIN [dbo].ProspectiveVendor pVen WITH (NOLOCK) ON pm.ProspectiveID = pVen.ProspectiveID					
					LEFT OUTER JOIN [dbo].VendorMaster vm WITH (NOLOCK) ON pVen.VendorID = vm.VendorID
				WHERE pm.ProspectiveID = @ProspectiveID
			
				SELECT bgCheck.CandidateBackGroundCheckID, 
					bgCheck.CandidateID,
					----bgCheck.BackGroundCheckDocument, --MODIFIED BY HARESH --NOT REQUIRED
					bgCheck.[FileName],
					bgCheck.FileExtension
					--,bgCheck.FileType
					--,bgCheck.ProspectiveID
				FROM [dbo].CandidateBackGroundCheck bgCheck WITH (NOLOCK) 					
				WHERE bgCheck.ProspectiveID = @ProspectiveID
			END	
		ELSE
			BEGIN
				SELECT	S.CandidateID
					,S.RequirementID
					,S.SelectionID
					,Amount=RRate.PayRateToCandidate
					,PayRateID=RRate.PayRateTypeID
					,RM.ClientID
				FROM Selection S  WITH (NOLOCK) 
					INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					LEFT JOIN RequirementRate RRate WITH (NOLOCK) ON RRate.RequirementID=RM.RequirementID
				WHERE S.SelectionID= @SelectionID

				
			END

	SET NOCOUNT OFF	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

