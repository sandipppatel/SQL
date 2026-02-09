CREATE PROCEDURE [Beta_usp_Get_DetailsOfApprovedRatesandSourceBySDM]
-- ===============================================  
-- Author  : Srishti Gaur  
-- Create date : 08-Jan-2025  
-- Description : CABID:11049  
-- ================================================  
    @OfferReceivedID INT = 0,
    @SelectionID INT = 0,
    @CompanyID TINYINT = 1
AS
BEGIN
    BEGIN TRY
        DECLARE @CandidateID INT;

        SET @CandidateID = (
            SELECT CandidateID
            FROM Selection WITH (NOLOCK)
            WHERE SelectionID = @SelectionID
        );

        SELECT  
            UENHT.SenderName,
            UENHT.DisplayReceiverName as ReceiverName,
			UENHT.ActionDateTime as ActionDateTime,
            UENHT.BillRateFromClient,  
            UENHT.PayRateToCandidate,
            --ORI.PayRateTypeID,
            PNM.PortalNameText as PortalName,
			UENHT.SenderID as UserID
        FROM 
            UserEmailNotificationHistorytxn UENHT WITH (NOLOCK)
        LEFT JOIN 
            CandidatePortal CP WITH (NOLOCK) 
			
        ON 
            CP.CandidateID = @CandidateID
        LEFT JOIN 
            [dbo].OfferReceivedInformation ORI WITH (NOLOCK) 
        ON 
            ORI.OfferReceivedID = @OfferReceivedID
		LEFT JOIN 
            PortalNameMaster PNM WITH (NOLOCK)
			ON PNM.PortalNameID = UENHT.PortalNameID
        WHERE 
            UENHT.SelectionID = @SelectionID 
			ORDER BY UENHT.ActionDateTime desc;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH
END;

GO

