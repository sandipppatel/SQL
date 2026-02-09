


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateTravel]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CT_LinkID UNIQUEIDENTIFIER = NULL,
@CT_TravelID INT = NULL,
@CT_IsRelyOnPublicTransportation BIT = NULL,
@CompanyID INT =1    
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID		
		-- ================================================================================
		-- Candidate Travel
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CT_TravelID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
							FROM CandidateTravel WITH (NOLOCK)
							WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO CandidateTravel (CompanyID, LinkID, CandidateID, TravelID, IsRelyOnPublicTransportation)
								VALUES (@CompanyID, @CT_LinkID, @CandidateID, @CT_TravelID, @CT_IsRelyOnPublicTransportation);
							END;
						ELSE					
							BEGIN
								UPDATE CandidateTravel
								SET TravelID = @CT_TravelID
								   ,IsRelyOnPublicTransportation = @CT_IsRelyOnPublicTransportation
								   ,LinkID = @CT_LinkID
								WHERE CandidateID = @CandidateID;
							END;
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

