from django.shortcuts import render, redirect
from myadmin.models import User,Feedback,Shelter,Product_form,Order_table,Pet,BoardingRequest
from myadmin.models import *
from myadmin.models import User
from django.db.models import Count,Sum
from django.utils import timezone
from django.db.models.functions import TruncMonth
import json
from django.views.decorators.csrf import csrf_exempt
from django.http import JsonResponse
from rest_framework.decorators import api_view
from rest_framework.response import Response
from myadmin.models import User
from myadmin.serializers import UserSerializer
from myadmin.serializers import *
from rest_framework.decorators import api_view

from rest_framework.response import Response
from django.contrib.auth.hashers import make_password, check_password
from django.db.models import Q
from django.core.paginator import Paginator
from rest_framework import status
import uuid
from django.core.mail import send_mail
from django.conf import settings
from .models import PasswordResetToken
from django.db import connection



from rest_framework import viewsets
from .serializers import (
    UserSerializer,
    FeedbackSerializer,
    ShelterSerializer,
    ProductSerializer,
    OrderSerializer,
    PetSerializer,
    PetHealthSerializer
)


import random
import string
from django.core.mail import send_mail
from rest_framework.decorators import api_view
from rest_framework.response import Response


def generate_password(length=8):
    return ''.join(random.choices(string.ascii_letters + string.digits, k=length))

@api_view(['POST'])
def forgot_password(request):
    email = request.data.get("email")

    if not email:
        return Response({"message": "Email required"}, status=400)

    try:
        user = User.objects.get(email=email)
    except User.DoesNotExist:
        return Response({"message": "Email not registered"}, status=404)

    # Generate new password
    new_password = generate_password(10)

    # 🔥 Hash password manually (IMPORTANT FIX)
    user.password = make_password(new_password)
    user.save()

    # Send email
    send_mail(
        subject="Your New Password - HappyPaws",
        message=f"Your new password is:\n\n{new_password}\n\nPlease login and change it immediately.",
        from_email=settings.EMAIL_HOST_USER,  # safer than None
        recipient_list=[email],
        fail_silently=False,
    )

    return Response({"message": "New password sent to your email"}, status=200)

from django.utils import timezone
from datetime import timedelta

from django.utils import timezone
from datetime import timedelta

@api_view(['POST'])
def reset_password(request):
    token = request.data.get("token")
    new_password = request.data.get("new_password")

    if not token or not new_password:
        return Response({"message": "Token and password required"}, status=400)

    try:
        record = PasswordResetToken.objects.get(token=token)
    except PasswordResetToken.DoesNotExist:
        return Response({"message": "Invalid or expired token"}, status=400)

    # Expiry check (15 minutes)
    if timezone.now() - record.created_at > timedelta(minutes=15):
        record.delete()
        return Response({"message": "Token expired"}, status=400)

    user = record.user

    # 🔥 Hash password manually (IMPORTANT FIX)
    user.password = make_password(new_password)
    user.save()

    record.delete()

    return Response({"message": "Password reset successful"}, status=200)

@api_view(['POST'])
def signup(request):
    try:
        data = request.data
        full_name = data.get('full_name')
        email = data.get('email')
        contact = data.get('contact')
        address = data.get('address')
        username = data.get('username')
        password = data.get('password')
        role = data.get('role', 'user')  # default to 'user' if not provided

        # Check for required fields
        if not all([full_name, email, contact, address, username, password]):
            return Response({"message": "All fields are required"}, status=status.HTTP_400_BAD_REQUEST)

        # Check if username or email already exists
        if User.objects.filter(Q(username=username) | Q(email=email)).exists():
            return Response({"message": "User with this username or email already exists"}, status=status.HTTP_400_BAD_REQUEST)

        # Hash password
        hashed_password = make_password(password)

        # Create user
        user = User(
            full_name=full_name,
            email=email,
            contact=contact,
            address=address,
            username=username,
            password=hashed_password,
            role=role
        )
        user.save()

        return Response({"message": "Signup successful"}, status=status.HTTP_201_CREATED)

    except Exception as e:
        return Response({"message": "Server error: " + str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


@api_view(['POST'])
def login(request):
    try:
        data = request.data
        identifier = data.get('identifier')
        password = data.get('password')
        role = data.get('role')

        if not identifier or not password or not role:
            return Response({"message": "All fields are required"}, status=status.HTTP_400_BAD_REQUEST)

        user = User.objects.get(Q(username=identifier) | Q(email=identifier))

        # Role check
        if user.role != role:
            return Response({"message": f"User role mismatch. Expected {user.role}"}, status=status.HTTP_403_FORBIDDEN)

        # Check hashed password
        if check_password(password, user.password):
            return Response({
        "message": "Login successful",
        "user": {
            "id": user.user_id,   # since you use custom PK
            "username": user.username,
            "full_name": user.full_name,
            "email": user.email,
            "contact": user.contact,
            "address": user.address,
        }
    }, status=200)

        else:
            return Response({"message": "Invalid password"}, status=status.HTTP_401_UNAUTHORIZED)

    except User.DoesNotExist:
        return Response({"message": "User not found"}, status=status.HTTP_404_NOT_FOUND)
    except Exception as e:
        return Response({"message": "Server error: " + str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)


@api_view(['POST'])
def add_pet(request):
    try:
        user_id = request.data.get('user_id')
        pet_name = request.data.get('pet_name')
        breed = request.data.get('breed')
        age = request.data.get('age')
        weight = request.data.get('weight')
        gender = request.data.get('gender')
        pet_image = request.FILES.get('pet_image')

        if not user_id:
            return Response({"message": "User ID required"}, status=400)

        user = User.objects.get(user_id=user_id)

        pet = Pet.objects.create(
            user=user,
            pet_name=pet_name,
            breed=breed,
            age=age,
            weight=weight,
            gender=gender,
            pet_image=pet_image
        )

        return Response({
            "message": "Pet added successfully",
            "pet_id": pet.pet_id
        }, status=status.HTTP_200_OK)

    except User.DoesNotExist:
        return Response({"message": "User not found"}, status=404)

    except Exception as e:
        return Response({"message": str(e)}, status=500)

@api_view(['GET'])
def get_user_pets(request, user_id):
    pets = Pet.objects.filter(user__user_id=user_id)

    pet_list = []

    for pet in pets:

        # Get related health records
        health_records = PetHealth.objects.filter(pet=pet)

        health_data = []
        for record in health_records:
            health_data.append({
                "pet_health_id": record.pet_health_id,
                "disease": record.disease,
                "allergies": record.allergies,
                "description": record.description,
                "medicine": record.medicine,
                "vaccine_name": record.vaccine_name,
                "last_vaccination": record.last_vaccination,
                "next_vaccination": record.next_vaccination,
                "reminder_status": record.reminder_status,
            })

        pet_list.append({
            "pet_id": pet.pet_id,
            "pet_name": pet.pet_name,
            "breed": pet.breed,
            "age": pet.age,
            "weight": pet.weight,
            "gender": pet.gender,
            "pet_image": request.build_absolute_uri(pet.pet_image.url) if pet.pet_image else "",
            "health_records": health_data   # ✅ IMPORTANT
        })

    return Response(pet_list)
from django.http import JsonResponse
from rest_framework.decorators import api_view
from .models import Pet, PetHealth

@api_view(['POST'])
def add_pet_health(request):
    if request.method == "POST":
        try:
            pet_id = request.POST.get("pet_id")

            if not pet_id:
                return JsonResponse(
                    {"error": "pet_id is required"},
                    status=400
                )

            # Get pet object
            pet = Pet.objects.get(pet_id=pet_id)

            # Create health record
            health = PetHealth.objects.create(
                pet=pet,
                disease=request.POST.get("disease"),
                allergies=request.POST.get("allergies"),
                medicine=request.POST.get("medicine"),
                description=request.POST.get("description"),
                vaccine_name=request.POST.get("vaccine_name"),
                last_vaccination=request.POST.get("last_vaccination"),
                next_vaccination=request.POST.get("next_vaccination"),
            )

            return JsonResponse({
                "message": "Health record added successfully",
                "health_id": health.pet_health_id  # <-- use the object’s field
            })

        except Pet.DoesNotExist:
            return JsonResponse(
                {"error": "Pet not found"},
                status=404
            )

        except Exception as e:
            return JsonResponse(
                {"error": str(e)},
                status=500
            )

    return JsonResponse(
        {"error": "Invalid request method"},
        status=400
    )

from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
import json
from .models import BoardingRequest, Shelter


def user_pets(request, user_id):

    pets = Pet.objects.filter(user_id=user_id)

    data = []

    for pet in pets:
        data.append({
            "pet_id": pet.pet_id,
            "pet_name": pet.pet_name
        })

    return JsonResponse(data, safe=False)

from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from django.shortcuts import get_object_or_404
from datetime import datetime
from .models import User, Pet, Shelter, BoardingRequest

from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from django.shortcuts import get_object_or_404
from datetime import datetime
from .models import User, Pet, Shelter, BoardingRequest

from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from django.shortcuts import get_object_or_404
from datetime import datetime
from .models import User, Pet, Shelter, BoardingRequest

from datetime import datetime

@api_view(['POST'])
def book_shelter(request):
    try:
        user_id = request.data.get('user_id')
        pet_id = request.data.get('pet_id')
        shelter_id = request.data.get('shelter_id')
        start_date = request.data.get('start_date')
        end_date = request.data.get('end_date')

        if not all([user_id, pet_id, shelter_id, start_date, end_date]):
            return Response({"error": "All fields are required."}, status=status.HTTP_400_BAD_REQUEST)

        user = get_object_or_404(User, user_id=user_id)
        pet = get_object_or_404(Pet, pet_id=pet_id)
        shelter = get_object_or_404(Shelter, shelter_id=shelter_id)

        # ✅ Convert dates
        start_dt = datetime.strptime(start_date, "%Y-%m-%d").date()
        end_dt = datetime.strptime(end_date, "%Y-%m-%d").date()

        if start_dt > end_dt:
            return Response({"error": "Start date cannot be after end date."}, status=status.HTTP_400_BAD_REQUEST)

        # ✅ CALCULATE DAYS
        total_days = (end_dt - start_dt).days + 1

        # ✅ GET PRICE PER DAY FROM SHELTER
        price_per_day = shelter.price

        # ✅ CALCULATE TOTAL
        total_amount = price_per_day * total_days

        # ✅ SAVE IN DB (IMPORTANT)
        boarding_request = BoardingRequest.objects.create(
            user=user,
            pet=pet,
            shelter=shelter,
            start_date=start_dt,
            end_date=end_dt,
            boarding_status='pending',

            price_per_day=price_per_day,   # ✅ snapshot
            total_amount=total_amount      # ✅ calculated
        )

        return Response({
            "message": "Booking request sent successfully!",
            "booking_id": boarding_request.request_id,
            "total_amount": total_amount   # optional
        }, status=status.HTTP_200_OK)

    except Exception as e:
        print("Booking error:", e)
        return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)


@api_view(['GET'])
def user_notifications(request, user_id):

    bookings = BoardingRequest.objects.filter(
        user__user_id=user_id,
        boarding_status__in=['approved', 'paid']
    )

    data = []

    for b in bookings:

        # 🔥 CHECK PAYMENT
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT payment_status 
                FROM shelter_payment
                WHERE request_id = %s
                LIMIT 1
            """, [b.request_id])

            result = cursor.fetchone()

        payment_status = result[0] if result else "pending"

        # ✅ Decide final status
        final_status = "paid" if payment_status == "completed" else "approved"

        data.append({
            "booking_id": b.request_id,
            "message": "Payment Completed" if final_status == "paid"
                       else "Shelter approved your booking",
            "status": final_status,

            "amount": float(b.total_amount) if b.total_amount else 0,
            "price_per_day": float(b.price_per_day) if b.price_per_day else 0,

            "start_date": str(b.start_date),
            "end_date": str(b.end_date),
        })

    return Response(data)


from django.utils import timezone
from .models import BoardingRequest
from django.db import connection

@api_view(['POST'])
def make_payment(request):
    try:
        booking_id = request.data.get('booking_id')
        amount = request.data.get('amount')
        payment_id = request.data.get('payment_id')

        # ✅ Validate input
        if not booking_id or not amount:
            return Response(
                {"error": "booking_id and amount required"},
                status=status.HTTP_400_BAD_REQUEST
            )

        booking = BoardingRequest.objects.get(request_id=booking_id)

        # ✅ Check if already paid (avoid duplicate)
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT * FROM shelter_payment 
                WHERE request_id = %s AND payment_status = 'completed'
            """, [booking_id])

            if cursor.fetchone():
                return Response({"message": "Already paid"})

        # ✅ Insert payment
        with connection.cursor() as cursor:
            cursor.execute("""
                INSERT INTO shelter_payment
                (request_id, user_id, shelter_id, amount, payment_mode, payment_status, payment_date)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, [
                booking.request_id,
                booking.user.user_id,
                booking.shelter.shelter_id,
                amount,
                'online',
                'completed',
                timezone.now()
            ])

        # ✅ OPTIONAL: update booking status
        booking.boarding_status = "paid"
        booking.save()

        return Response({
            "message": "Payment stored successfully",
            "payment_id": payment_id
        })

    except BoardingRequest.DoesNotExist:
        return Response({"error": "Booking not found"}, status=404)

    except Exception as e:
        return Response({"error": str(e)}, status=400)






        
class UserViewSet(viewsets.ModelViewSet):
    queryset = User.objects.all()
    serializer_class = UserSerializer


class FeedbackViewSet(viewsets.ModelViewSet):
    queryset = Feedback.objects.all()
    serializer_class = FeedbackSerializer


class ShelterViewSet(viewsets.ModelViewSet):
    queryset = Shelter.objects.all()
    serializer_class = ShelterSerializer


class ProductViewSet(viewsets.ModelViewSet):
    queryset = Product_form.objects.all()
    serializer_class = ProductSerializer


class OrderViewSet(viewsets.ModelViewSet):
    queryset = Order_table.objects.all()
    serializer_class = OrderSerializer


class PetViewSet(viewsets.ModelViewSet):
    queryset = Pet.objects.all()
    serializer_class = PetSerializer


class PetHealthViewSet(viewsets.ModelViewSet):
    queryset = PetHealth.objects.all()
    serializer_class = PetHealthSerializer

# Create your views here.
def index(request):
    total_users = User.objects.count()
    total_shelters = Shelter.objects.count()
    total_orders = Order_table.objects.count()

    
    # 1. Customers by role
    customers_data = User.objects.values('role').annotate(count=Count('user_id'))
    roles = [entry['role'] for entry in customers_data]
    counts = [entry['count'] for entry in customers_data]

    # 2. Orders per month
    orders_by_month = (
        Order_table.objects
        .annotate(month=TruncMonth('order_date'))
        .values('month')
        .annotate(count=Count('order_id'))
        .order_by('month')
    )
    months = [entry['month'].strftime("%b %Y") for entry in orders_by_month]
    orders_count = [entry['count'] for entry in orders_by_month]

    # 3. Revenue per month
    revenue_by_month = (
        Order_table.objects
        .annotate(month=TruncMonth('order_date'))
        .values('month')
        .annotate(total_revenue=Sum('TotalAmount'))
        .order_by('month')
    )
    revenue_months = [entry['month'].strftime("%b %Y") for entry in revenue_by_month]
    revenue_data = [float(entry['total_revenue']) for entry in revenue_by_month]

    context = {
        'total_users': total_users,
        'total_shelters': total_shelters,
        'total_orders': total_orders,
        'roles': roles,
        'counts': counts,
        'months': months,
        'orders_count': orders_count,
        'revenue_months': revenue_months,
        'revenue_data': revenue_data,
    }
    return render(request, 'myadmin/index.html', context)

def demo(request):
    return render(request,'myadmin/demo.html')

def layout(request):
    return render(request,'myadmin/layout.html')

def login_screen(request):
    return render(request,'myadmin/login_screen.html')

def user(request):
    users = User.objects.all()  
    return render(request, 'myadmin/user.html', {'users': users})


def feedback(request):
    feedbacks = Feedback.objects.all()
    return render(request, 'myadmin/feedback.html', {
        'feedbacks': feedbacks
    })



def shelter(request):
    query = request.GET.get('q')  # search input
    shelters = Shelter.objects.all().order_by('-timestamp')

    if query:
        shelters = shelters.filter(
            Q(shelter_name__icontains=query) |
            Q(city__icontains=query) |
            Q(area__icontains=query) |
            Q(pincode__icontains=query)
        )

    context = {
        'shelters': shelters,
        'query': query
    }
    return render(request, 'myadmin/shelter.html', context)



def product_form(request):
    products = Product_form.objects.all()
    return render(request, 'myadmin/product.html', {
        'products': products
    })

def product_form(request):
    query = request.GET.get('q', '')   

    products = Product_form.objects.all().order_by('-timestamp')

    if query:
        products = products.filter(
            Q(product_name__icontains=query) |
            Q(category__icontains=query)
        )

    paginator = Paginator(products, 5)
    page_number = request.GET.get('page')
    page_obj = paginator.get_page(page_number)

    return render(request, 'myadmin/view_product.html', {
        'page_obj': page_obj,
        'query': query
    })


def add_product(request):
    if request.method == "POST":
        product_name = request.POST.get("product_name")
        category = request.POST.get("category")
        price = request.POST.get("price")
        description = request.POST.get("description")
        age_range = request.POST.get("age_range")
        product_image = request.FILES.get("product_image")  # keep file object

        # Save product
        product = Product_form(
            product_name=product_name,
            category=category,
            price=price,
            description=description,
            age_range=age_range,
            product_image=product_image  # pass the actual file
        )
        product.save()

        return redirect('/myadmin/view_product')

    products = Product_form.objects.all()
    return render(request, "myadmin/product.html", {'products': products})


def view_product(request):
    products = Product_form.objects.all().order_by('-timestamp')

    paginator = Paginator(products, 5)  # 5 products per page
    page_number = request.GET.get('page')
    page_obj = paginator.get_page(page_number)

    return render(request, 'myadmin/view_product.html', {
        'page_obj': page_obj
    })

def order_table(request):
    orders = Order_table.objects.all()
    return render(request, 'myadmin/order_table.html', {
        'orders': orders
    })


# def view_pet(request):
#     pets = Pet.objects.prefetch_related('health_records')
#     return render(request, 'myadmin/view_pet.html', {'pets': pets})



def view_pet(request, id):
    pets = (
        Pet.objects
        .filter(user_id=id)        
        .prefetch_related('health_records')
    )
    return render(request, 'myadmin/view_pet.html', {'pets': pets})




def product_delete(request, id):
    result = Product_form.objects.get(pk=id)
    result.delete()
    return redirect('/myadmin/view_product')


def product_edit(request, id):
    result = Product_form.objects.get(pk=id)

    context = {
        'result': result
    }
    return render(request, '/myadmin/product_edit.html', context)



def product_update(request, id):
    product = Product_form.objects.get(pk=id)
    
    if request.method == 'POST':
        product.product_name = request.POST.get('product_name')
        product.category = request.POST.get('category')
        product.price = request.POST.get('price')
        product.age_range = request.POST.get('age_range')
        product.description = request.POST.get('description')

        # Handle image update
        if request.FILES.get('product_image'):
            product.product_image = request.FILES['product_image']
        
        product.save()
        return redirect('view_product')  # after update, go to product list

    # If GET request (optional)
    return render(request, 'product_edit.html', {'result': product})


def add_shelter(request):
    if request.method == "POST":
        Shelter.objects.create(
            shelter_name=request.POST.get('shelter_name'),

            address1=request.POST.get('address1'),
            address2=request.POST.get('address2'),
            landmark=request.POST.get('landmark'),
            area=request.POST.get('area'),
            city=request.POST.get('city'),
            pincode=request.POST.get('pincode'),

            price=request.POST.get('price'),
            contact=request.POST.get('contact'),
            capacity=request.POST.get('capacity'),
            available_slot_count=request.POST.get('available_slot_count'),
            timestamp=timezone.now()
        )

        return redirect('/myadmin/shelter')  # change if needed

    return render(request, 'myadmin/add_shelter.html')


def shelter_delete(request, id):
    shelter = Shelter.objects.get(pk=id)
    shelter.delete()
    return redirect('/myadmin/shelter')  # Change URL if needed



def shelter_edit(request, id):
    shelter = Shelter.objects.get(pk=id)
    
    context = {
        'result': shelter
    }
    return render(request, 'myadmin/shelter_edit.html', context)



def shelter_update(request, id):
    shelter = Shelter.objects.get(pk=id)

    if request.method == 'POST':
        shelter.shelter_name = request.POST.get('shelter_name')
        shelter.price = request.POST.get('price')
        shelter.contact = request.POST.get('contact')
        shelter.capacity = request.POST.get('capacity')
        shelter.available_slot_count = request.POST.get('available_slot_count')

        shelter.address1 = request.POST.get('address1')
        shelter.address2 = request.POST.get('address2')
        shelter.area = request.POST.get('area')
        shelter.city = request.POST.get('city')
        shelter.landmark = request.POST.get('landmark')
        shelter.pincode = request.POST.get('pincode')

        shelter.save()
        return redirect('/myadmin/shelter')  # Change URL if needed

    return render(request, 'myadmin/shelter_edit.html', {'result': shelter})


def product_details(request, id):
    product = Product_form.objects.filter(product_id=id).first()       
    
    return render(request, 'myadmin/product_details.html', {'product': product})
