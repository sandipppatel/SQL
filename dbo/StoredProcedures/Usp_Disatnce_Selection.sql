
CREATE PROCEDURE [Usp_Disatnce_Selection]
	/*
Author		: Haresh Kyada
Created On	: 20/07/2018
*/
	@SelectionID int=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		Select 
			concat( CZM.Latitude, ',',CZM.Longitude) as CandidateLoc		
			,concat( RZM.Latitude,',',RZM.Longitude) as RequirmentLoc
			
		FROM Selection S WITH (NOLOCK)
		LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CCT.CandidateID=S.CandidateID
		LEFT JOIN AddressMaster CAM WITH (NOLOCK) ON CAM.AddressID=CCT.AddressID
		LEFT JOIN ZIPCodeMaster CZM WITH (NOLOCK) ON CAM.ZIPCodeID=CZM.ZIPCodeID
		LEFT JOIN RequirementLocation  RL WITH (NOLOCK) ON RL.RequirementID=s.RequirementID
		LEFT JOIN AddressMaster RAM WITH (NOLOCK) ON RAM.AddressID=rl.AddressID
		LEFT JOIN ZIPCodeMaster RZM WITH (NOLOCK) ON RAM.ZIPCodeID=RZM.ZIPCodeID


		WHERE S.SelectionID =@SelectionID		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

