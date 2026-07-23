from abc import ABC, abstractmethod
import random

class SMSServiceInterface(ABC):
    @abstractmethod
    def send_otp(self, phone: str, otp: str) -> bool:
        pass

class LocalSMSService(SMSServiceInterface):
    def send_otp(self, phone: str, otp: str) -> bool:
        # In a real production app, this connects to an SMS gateway (e.g., Twilio, SSLWireless)
        print(f"\n[{'*' * 30}]")
        print(f"MOCK SMS SENT TO {phone}")
        print(f"OTP CODE: {otp}")
        print(f"[{'*' * 30}]\n")
        return True

# Initialize a default provider for dependency injection
sms_service = LocalSMSService()

def generate_otp() -> str:
    return str(random.randint(100000, 999999))
