
CREATE PROCEDURE [Usp_IU_EmploymentSponsorship]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 03-09-2018
-- Description	: Insert or update Employment Sponsorship
-- =============================================
@EmploymentSponsorshipID INT =0,
@EmploymentOATXNID INT=0,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@Rate numeric(8,2) = NULL,
@SponsorshipEmploymentStatusID INT =0,
@StatusExpiryDate DATETIME=NULL,
@SponsorshipTypeID INT =0,
@IsApproved bit=0,
@CreatedOrModifiedBy INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			Insert Into EmploymentSponsorship(			
						 EmploymentOATXNID
						,StartDate
						,EndDate
						,Rate
						,SponsorshipEmploymentStatusID
						,StatusExpiryDate
						,SponsorshipTypeID
						,IsApproved
						,CreatedBy
						,CreatedDate
						)
					Values(
						@EmploymentOATXNID						
						,@StartDate
						,@EndDate
						,@Rate
						,@SponsorshipEmploymentStatusID
						,@StatusExpiryDate
						,@SponsorshipTypeID
						,@IsApproved
						,@CreatedOrModifiedBy
						,GEtDate())

		SET @ID = IDENT_CURRENT('EmploymentSponsorship')

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

