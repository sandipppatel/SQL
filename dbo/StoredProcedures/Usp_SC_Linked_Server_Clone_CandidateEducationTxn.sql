


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateEducationTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CE_LinkID UNIQUEIDENTIFIER = NULL,
@CE_SchoolName varchar(250)=NULL,
@CE_DegreeName varchar (250)=NULL,
@CE_AreaOfStudy varchar (250)=NULL,
@CE_Description varchar (250)=NULL,
@CE_StartDate datetime=null,
@CE_EndDate datetime=null,
@CE_Address varchar(250)=NULL,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID	
		-- ================================================================================
		-- Candidate Education
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CE_LinkID IS NOT NULL AND @CE_SchoolName IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
							FROM CandidateEducationTxn WITH (NOLOCK)
							WHERE LinkID = @CE_LinkID AND CandidateID=@CandidateID)
							BEGIN
								INSERT INTO CandidateEducationTxn (CandidateID,SchoolName,DegreeName,AreaOfStudy,Description,StartDate,EndDate,Address,LinkID)
								VALUES (@CandidateID, @CE_SchoolName, @CE_DegreeName,@CE_AreaOfStudy,@CE_Description,@CE_StartDate,@CE_EndDate,@CE_Address,@CE_LinkID);
							END;
						ELSE					
							BEGIN
								UPDATE CandidateEducationTxn
								SET SchoolName = @CE_SchoolName								   
									,DegreeName = @CE_DegreeName									
									,AreaOfStudy=@CE_AreaOfStudy
									,Description=@CE_Description
									,StartDate=@CE_StartDate
									,EndDate=@CE_EndDate
									,Address=@CE_Address
									,LinkID=@CE_LinkID
								WHERE LinkID = @CE_LinkID AND CandidateID=@CandidateID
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

