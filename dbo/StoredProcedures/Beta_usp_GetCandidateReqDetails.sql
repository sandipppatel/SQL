-- =============================================
-- Author:		Sweta rana
-- Create date: 26-11-2018
-- Description:Get Candidate and Requirement Details
-- 	Parameters	:	Exec [Beta_usp_GetCandidateReqDetails] 1,1242425,46106
-- =============================================
CREATE PROCEDURE [Beta_usp_GetCandidateReqDetails]
	
	@CompanyID tinyint = 0,
	@CandidateID INT=0,
	@RequirementID INT=0
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	BEGIN
		Select c.CandidateID,c.FirstName,c.LastName,c.Email from CandidateMaster c WITH(NOLOCK) Where C.CandidateID=@CandidateID and CompanyID = @CompanyID

		Select rm.RequirementID,jtm.JobTitleID,rm.RequirementCode,jtm.JobTitleText,ctm.CityName,stm.StateShortName ,
		EmailSubject=(isnull(rm.RequirementCode,'')+'-'+isnull(jtm.JobTitleText,'')+'-'+isnull(ctm.CityName,'')+','+isnull(stm.StateShortName,''))
		   FROM 
		   RequirementMaster rm WITH (NOLOCK)
			   INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
			   INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
			   LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
			   LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
			   LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
			   LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID
			   LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID
			   where rm.RequirementID=@RequirementID
			   and RM.CompanyID = @CompanyID
	END
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

--Exec [Beta_usp_GetCandidateReqDetails] 1,0,46053

GO

